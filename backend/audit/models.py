from django.core.serializers.json import DjangoJSONEncoder
from django.db import models
from django.db.models.functions import Now

from core.db import UUIDv7
from core.money import MoneyAttribute


class PaymentStatus(models.TextChoices):
    RECORDED = "recorded", "Recorded"
    CONFIRMED = "confirmed", "Confirmed"
    FAILED = "failed", "Failed"
    REVERSED = "reversed", "Reversed"
    PAID_OUT = "paid_out", "Paid out"


class AuditEvent(models.Model):
    """One sensitive action, kept forever. The database refuses edits and deletes.

    People and organisations are stored as plain IDs, not foreign keys: deleting an account
    must not touch the audit trail, and the trail holds no phone numbers or emails.
    """

    id = models.UUIDField(primary_key=True, db_default=UUIDv7(), editable=False)
    occurred_at = models.DateTimeField(db_default=Now(), editable=False)
    action = models.CharField(max_length=64)
    actor_id = models.UUIDField(
        null=True, blank=True, help_text="User who acted; empty for the system."
    )
    organisation_id = models.UUIDField(null=True, blank=True)
    target_type = models.CharField(
        max_length=64, help_text='Model label, e.g. "organisations.membership".'
    )
    target_id = models.CharField(max_length=64)
    changes = models.JSONField(
        default=dict, encoder=DjangoJSONEncoder, help_text='{"field": [before, after]}'
    )

    # Money events (payments, reversals, payouts).
    amount_hundredths = models.BigIntegerField(null=True, blank=True)
    # NULL together with amount_hundredths when the event moves no money.
    amount_currency = models.CharField(max_length=3, null=True, blank=True)  # noqa: DJ001
    amount = MoneyAttribute()
    payer_id = models.UUIDField(null=True, blank=True)
    receiver_id = models.UUIDField(null=True, blank=True)
    payment_reference = models.CharField(max_length=100, blank=True)
    payment_status = models.CharField(max_length=16, choices=PaymentStatus.choices, blank=True)

    request_id = models.CharField(max_length=64, blank=True)
    ip_address = models.GenericIPAddressField(null=True, blank=True)

    class Meta:
        ordering = ("-occurred_at",)
        indexes = (
            models.Index(fields=("organisation_id", "-occurred_at"), name="audit_by_organisation"),
            models.Index(fields=("target_type", "target_id"), name="audit_by_target"),
            models.Index(fields=("actor_id", "-occurred_at"), name="audit_by_actor"),
        )
        constraints = (
            models.CheckConstraint(
                condition=(
                    models.Q(amount_hundredths__isnull=True, amount_currency__isnull=True)
                    | models.Q(amount_hundredths__isnull=False, amount_currency__isnull=False)
                ),
                name="audit_amount_has_currency",
            ),
        )

    def __str__(self):
        return f"{self.action} {self.target_type}:{self.target_id}"
