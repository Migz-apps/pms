"""Expenses: money the landlord paid out for a building or a unit, each posted to the ledger
in the transaction that records it. Repair costs are the first kind; other kinds and their
own pages come with expense tracking (step 14). Never changed or deleted (the database
refuses it, see migration 0002): a mistake is undone by a reversal, a new expense naming
the one it undoes, as with deposits."""

from django.conf import settings
from django.db import models
from django.db.models import Q

from billing.models import Payment
from core.money import MoneyAttribute
from maintenance.models import RepairRequest
from organisations.models import OrganisationOwnedModel
from properties.models import Building, Unit


class Expense(OrganisationOwnedModel):
    class Category(models.TextChoices):
        REPAIRS = "repairs", "Repairs"

    building = models.ForeignKey(Building, on_delete=models.PROTECT, related_name="expenses")
    unit = models.ForeignKey(
        Unit, on_delete=models.PROTECT, null=True, blank=True, related_name="expenses"
    )
    repair = models.ForeignKey(
        RepairRequest, on_delete=models.PROTECT, null=True, blank=True, related_name="costs"
    )
    category = models.CharField(max_length=16, choices=Category.choices)
    amount_hundredths = models.BigIntegerField()
    amount_currency = models.CharField(max_length=3)
    amount = MoneyAttribute()
    paid_on = models.DateField()
    method = models.CharField(max_length=16, choices=Payment.Method.choices)
    # Who was paid, for example the plumber.
    paid_to = models.CharField(max_length=150, blank=True)
    note = models.CharField(max_length=300, blank=True)
    # Set on a reversal: the expense it undoes, for its whole amount, with the reason.
    reverses = models.OneToOneField(
        "self", on_delete=models.PROTECT, null=True, blank=True, related_name="reversal"
    )
    reason = models.CharField(max_length=300, blank=True)
    # The ID the phone gave the record when it was made offline: the same record is never
    # made twice, however late a phone sends it again.
    client_id = models.CharField(  # noqa: DJ001
        max_length=64, null=True, blank=True, editable=False
    )
    recorded_by = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True, related_name="+"
    )

    class Meta:
        ordering = ("paid_on", "created_at")
        constraints = (
            models.CheckConstraint(
                condition=Q(amount_hundredths__gt=0), name="expense_amount_positive"
            ),
            models.CheckConstraint(
                condition=Q(reverses__isnull=True) | ~Q(reason=""),
                name="expense_reversal_has_reason",
            ),
            models.UniqueConstraint(
                fields=("organisation", "client_id"),
                condition=Q(client_id__isnull=False),
                name="expense_recorded_once",
            ),
        )

    def __str__(self):
        prefix = "Reversal of " if self.reverses_id else ""
        return f"{prefix}{self.get_category_display()} {self.amount} on {self.paid_on}"
