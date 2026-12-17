"""Tenants, their leases, deposits and lease documents. Tenants, leases and deposit entries
are kept offline in the app; documents are uploaded online only and listed offline;
invitations are online only."""

import uuid

from django.conf import settings
from django.core.validators import validate_email
from django.db import models
from django.db.models import Q

from accounts.encryption import EncryptedTextField, contact_fingerprint
from accounts.models import E164_PHONE, FINGERPRINT_FIELDS, FINGERPRINT_LENGTH
from core.models import BaseModel
from core.money import MoneyAttribute
from organisations.models import Organisation, OrganisationOwnedModel
from properties.models import Unit
from tenancies.late_fee_terms import LATE_FEE_COMPLETE, LateFeeKind

# How often rent is due, in months: monthly, quarterly, twice a year or yearly.
RENT_PERIOD_MONTHS = (1, 3, 6, 12)
# Day of the month rent is due. Up to 28, so it exists in every month.
LAST_DUE_DAY = 28


class Tenant(OrganisationOwnedModel):
    """Someone renting from the organisation. The record is the landlord's own: it exists
    without an account (most tenants have none at first) and is linked to one when the
    person joins, by an accepted request or an invitation code."""

    full_name = models.CharField(max_length=150)
    # Encrypted like account contacts; the fingerprints find them and keep them unique in
    # the organisation.
    phone = EncryptedTextField(null=True, blank=True, validators=[E164_PHONE])
    email = EncryptedTextField(null=True, blank=True, validators=[validate_email])
    phone_fingerprint = models.CharField(  # noqa: DJ001
        max_length=FINGERPRINT_LENGTH, null=True, editable=False
    )
    email_fingerprint = models.CharField(  # noqa: DJ001
        max_length=FINGERPRINT_LENGTH, null=True, editable=False
    )
    notes = models.CharField(max_length=1000, blank=True)
    user = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name="tenancies",
    )
    archived_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        constraints = (
            models.UniqueConstraint(
                fields=("organisation", "phone_fingerprint"),
                condition=Q(phone_fingerprint__isnull=False),
                name="tenant_phone_once_per_organisation",
            ),
            models.UniqueConstraint(
                fields=("organisation", "email_fingerprint"),
                condition=Q(email_fingerprint__isnull=False),
                name="tenant_email_once_per_organisation",
            ),
            models.UniqueConstraint(
                fields=("organisation", "user"),
                condition=Q(user__isnull=False),
                name="tenant_account_once_per_organisation",
            ),
        )

    def __str__(self):
        return self.full_name

    def save(self, *args, **kwargs):
        self.phone = self.phone or None
        self.email = (self.email or "").strip().lower() or None
        for field, column in FINGERPRINT_FIELDS.items():
            setattr(self, column, contact_fingerprint(field, getattr(self, field)))
        if kwargs.get("update_fields") is not None:
            kwargs["update_fields"] = {*kwargs["update_fields"], *FINGERPRINT_FIELDS.values()}
        super().save(*args, **kwargs)


class Lease(OrganisationOwnedModel):
    """The terms a tenant rents a unit on, as the landlord's own lease says. One active lease
    per unit; ending it keeps it with its history."""

    unit = models.ForeignKey(Unit, on_delete=models.PROTECT, related_name="leases")
    tenant = models.ForeignKey(Tenant, on_delete=models.PROTECT, related_name="leases")
    start_date = models.DateField()
    # Empty for a lease that runs until notice is given.
    end_date = models.DateField(null=True, blank=True)
    rent_hundredths = models.BigIntegerField()
    rent_currency = models.CharField(max_length=3)
    rent = MoneyAttribute()
    rent_period_months = models.PositiveSmallIntegerField(
        choices=[(months, str(months)) for months in RENT_PERIOD_MONTHS]
    )
    due_day = models.PositiveSmallIntegerField()
    # Optional: what the lease asks; deposit entries record what was actually paid.
    deposit_hundredths = models.BigIntegerField(null=True, blank=True)
    deposit_currency = models.CharField(max_length=3, null=True, blank=True)  # noqa: DJ001
    deposit = MoneyAttribute()
    # As the lease says: Rwanda sets no single legal default.
    notice_days = models.PositiveSmallIntegerField(null=True, blank=True)
    # Optional late fee: see tenancies.late_fee_terms.
    late_fee_kind = models.CharField(max_length=8, choices=LateFeeKind.choices, blank=True)
    late_fee_amount_hundredths = models.BigIntegerField(null=True, blank=True)
    late_fee_amount_currency = models.CharField(  # noqa: DJ001
        max_length=3, null=True, blank=True
    )
    late_fee_amount = MoneyAttribute()
    late_fee_percent = models.DecimalField(max_digits=5, decimal_places=2, null=True, blank=True)
    late_fee_grace_days = models.PositiveSmallIntegerField(null=True, blank=True)
    # The first day rent is charged, set by the server (see billing.schedule): the start
    # for a new lease, the next due day for one already running when it was recorded.
    billing_starts_on = models.DateField(null=True, blank=True, editable=False)
    ended_on = models.DateField(null=True, blank=True)
    # The tenant confirmed these terms; cleared when a key term changes.
    acknowledged_at = models.DateTimeField(null=True, blank=True)
    acknowledged_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name="+",
    )

    class Meta:
        constraints = (
            models.UniqueConstraint(
                fields=("unit",),
                condition=Q(ended_on__isnull=True),
                name="lease_one_active_per_unit",
            ),
            models.CheckConstraint(
                condition=Q(end_date__isnull=True) | Q(end_date__gte=models.F("start_date")),
                name="lease_ends_after_it_starts",
            ),
            models.CheckConstraint(condition=Q(rent_hundredths__gt=0), name="lease_rent_positive"),
            models.CheckConstraint(
                condition=Q(rent_period_months__in=RENT_PERIOD_MONTHS),
                name="lease_rent_period_known",
            ),
            models.CheckConstraint(
                condition=Q(due_day__gte=1, due_day__lte=LAST_DUE_DAY),
                name="lease_due_day_in_every_month",
            ),
            models.CheckConstraint(
                condition=Q(deposit_hundredths__isnull=True, deposit_currency__isnull=True)
                | Q(deposit_hundredths__gte=0, deposit_currency__isnull=False),
                name="lease_deposit_with_currency",
            ),
            models.CheckConstraint(condition=LATE_FEE_COMPLETE, name="lease_late_fee_complete"),
        )

    def __str__(self):
        return f"{self.tenant} in {self.unit}"


class DepositEntry(OrganisationOwnedModel):
    """Money held as a deposit: received, deducted (with the reason) or refunded. Entries
    are never changed or deleted, which the database enforces; a mistake is undone by a
    reversal, a new entry naming it, once and with a reason. Each entry is posted to the
    ledger (see tenancies.deposits)."""

    class Kind(models.TextChoices):
        RECEIVED = "received", "Received"
        DEDUCTION = "deduction", "Deduction"
        REFUND = "refund", "Refund"
        REVERSAL = "reversal", "Reversal"

    lease = models.ForeignKey(Lease, on_delete=models.PROTECT, related_name="deposit_entries")
    kind = models.CharField(max_length=16, choices=Kind.choices)
    amount_hundredths = models.BigIntegerField()
    amount_currency = models.CharField(max_length=3)
    amount = MoneyAttribute()
    entry_date = models.DateField()
    reason = models.CharField(max_length=300, blank=True)
    # The entry a reversal undoes; an entry is reversed at most once.
    reverses = models.OneToOneField(
        "self", on_delete=models.PROTECT, null=True, blank=True, related_name="reversal"
    )
    # The ID the phone gave the entry when it was made offline: the same entry is never
    # recorded twice, however late a phone sends it again.
    client_id = models.CharField(max_length=64, null=True, blank=True, editable=False)  # noqa: DJ001
    recorded_by = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True, related_name="+"
    )

    class Meta:
        verbose_name_plural = "deposit entries"
        ordering = ("entry_date", "created_at")
        constraints = (
            models.CheckConstraint(
                condition=Q(amount_hundredths__gt=0), name="deposit_entry_amount_positive"
            ),
            models.CheckConstraint(
                condition=~Q(kind__in=("deduction", "reversal")) | ~Q(reason=""),
                name="deposit_deduction_or_reversal_has_reason",
            ),
            models.CheckConstraint(
                condition=Q(kind="reversal", reverses__isnull=False)
                | (~Q(kind="reversal") & Q(reverses__isnull=True)),
                name="deposit_reversal_names_its_entry",
            ),
            models.UniqueConstraint(
                fields=("organisation", "client_id"),
                condition=Q(client_id__isnull=False),
                name="deposit_entry_recorded_once",
            ),
        )

    def __str__(self):
        return f"{self.get_kind_display()} {self.amount}"


def _document_path(document, filename):
    # Random names: the uploaded file name is never kept.
    extension = "pdf" if document.kind == LeaseDocument.Kind.PDF else "jpg"
    return f"lease-documents/{document.organisation_id}/{uuid.uuid4().hex}.{extension}"


class LeaseDocument(OrganisationOwnedModel):
    """The landlord's own lease, as a PDF or as photos of the paper. Optional. PDFs are
    stored as uploaded (they are the evidence); photos are re-saved without metadata."""

    class Kind(models.TextChoices):
        PDF = "pdf", "PDF"
        PHOTO = "photo", "Photo"

    lease = models.ForeignKey(Lease, on_delete=models.CASCADE, related_name="documents")
    kind = models.CharField(max_length=8, choices=Kind.choices)
    file = models.FileField(upload_to=_document_path)
    pages = models.PositiveSmallIntegerField(default=1)
    size_bytes = models.PositiveIntegerField()
    position = models.PositiveSmallIntegerField(default=0)
    uploaded_by = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True, related_name="+"
    )

    class Meta:
        ordering = ("position", "created_at")

    def __str__(self):
        return f"{self.get_kind_display()} of {self.lease}"


class TenantInvitation(BaseModel):
    """A code a landlord gives a tenant so they can join from the app. Online only: only a
    keyed hash of the code is stored, it works once and expires."""

    organisation = models.ForeignKey(
        Organisation, on_delete=models.CASCADE, related_name="tenant_invitations"
    )
    tenant = models.ForeignKey(Tenant, on_delete=models.CASCADE, related_name="invitations")
    code_hash = models.CharField(max_length=FINGERPRINT_LENGTH, unique=True)
    expires_at = models.DateTimeField()
    used_at = models.DateTimeField(null=True, blank=True)
    cancelled_at = models.DateTimeField(null=True, blank=True)
    created_by = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.PROTECT, related_name="+"
    )

    def __str__(self):
        return f"Invitation for {self.tenant}"


class InvitationTry(BaseModel):
    """A code someone typed that did not work, counted for the hourly limit."""

    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="+")

    class Meta:
        indexes = (models.Index(fields=("user", "created_at"), name="invitation_try_by_user"),)

    def __str__(self):
        return f"Invitation try by {self.user_id}"
