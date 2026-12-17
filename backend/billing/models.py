"""Billing: what tenants are asked to pay (invoices), what they paid (payments, each with
its receipt) and reversals that undo either. Each is a money event posted to the ledger in
the same transaction, and none is ever changed or deleted: the database refuses it (see
billing migration 0002). Rent invoices, late fees, credits and receipts are made by the
server; payments, one-off charges and reversals can also be made offline on a phone.
"""

from django.conf import settings
from django.db import models
from django.db.models import Q

from core.models import BaseModel
from core.money import MoneyAttribute
from organisations.models import Organisation, OrganisationOwnedModel
from tenancies.models import Lease


def _client_id():
    # The ID the phone gave the record when it was made offline: the same record is never
    # made twice, however late a phone sends it again.
    return models.CharField(max_length=64, null=True, blank=True, editable=False)


def _recorded_by():
    # Empty when the server made the record on its own (rent, late fees, credits).
    return models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True, related_name="+"
    )


def _recorded_once(name):
    return models.UniqueConstraint(
        fields=("organisation", "client_id"), condition=Q(client_id__isnull=False), name=name
    )


class Invoice(OrganisationOwnedModel):
    """One charge to a lease's tenant: a rent period, a one-off charge, a late fee or an
    opening balance. A credit gives back unused days of a rent invoice."""

    class Kind(models.TextChoices):
        RENT = "rent", "Rent"
        SERVICE_CHARGE = "service_charge", "Service charge"
        UTILITIES = "utilities", "Utilities"
        LATE_FEE = "late_fee", "Late fee"
        OTHER = "other", "Other"
        OPENING_BALANCE = "opening_balance", "Opening balance"
        CREDIT = "credit", "Credit"

    lease = models.ForeignKey(Lease, on_delete=models.PROTECT, related_name="invoices")
    kind = models.CharField(max_length=16, choices=Kind.choices)
    number = models.CharField(max_length=24)
    amount_hundredths = models.BigIntegerField()
    amount_currency = models.CharField(max_length=3)
    amount = MoneyAttribute()
    issue_date = models.DateField()
    due_date = models.DateField()
    # The days a rent invoice (or a credit) covers, first and last included.
    period_start = models.DateField(null=True, blank=True)
    period_end = models.DateField(null=True, blank=True)
    note = models.CharField(max_length=300, blank=True)
    credits = models.OneToOneField(
        "self", on_delete=models.PROTECT, null=True, blank=True, related_name="credit"
    )
    late_fee_for = models.OneToOneField(
        "self", on_delete=models.PROTECT, null=True, blank=True, related_name="late_fee"
    )
    client_id = _client_id()
    recorded_by = _recorded_by()

    class Meta:
        ordering = ("due_date", "created_at")
        constraints = (
            models.CheckConstraint(
                condition=Q(amount_hundredths__gt=0), name="invoice_amount_positive"
            ),
            models.UniqueConstraint(
                fields=("organisation", "number"), name="invoice_number_once_per_organisation"
            ),
            # A rent period is invoiced once: a reversed one is never issued again.
            models.UniqueConstraint(
                fields=("lease", "period_start"),
                condition=Q(kind="rent"),
                name="invoice_rent_period_once",
            ),
            models.CheckConstraint(
                condition=Q(period_start__isnull=True, period_end__isnull=True)
                | Q(period_start__isnull=False, period_end__gte=models.F("period_start")),
                name="invoice_period_complete",
            ),
            models.CheckConstraint(
                condition=~Q(kind__in=("rent", "credit")) | Q(period_start__isnull=False),
                name="invoice_rent_has_period",
            ),
            models.CheckConstraint(
                condition=Q(kind="credit", credits__isnull=False)
                | (~Q(kind="credit") & Q(credits__isnull=True)),
                name="invoice_credit_names_its_invoice",
            ),
            models.CheckConstraint(
                condition=Q(kind="late_fee", late_fee_for__isnull=False)
                | (~Q(kind="late_fee") & Q(late_fee_for__isnull=True)),
                name="invoice_late_fee_names_its_invoice",
            ),
            _recorded_once("invoice_recorded_once"),
        )

    def __str__(self):
        return f"{self.number} {self.get_kind_display()} {self.amount}"


class Payment(OrganisationOwnedModel):
    """Money a tenant paid towards a lease. Recorded by hand for now (cash, bank or mobile
    money paid outside the app); payments made in the app will arrive the same way."""

    class Method(models.TextChoices):
        CASH = "cash", "Cash"
        BANK = "bank", "Bank"
        MOBILE_MONEY = "mobile_money", "Mobile money"

    class Channel(models.TextChoices):
        BY_HAND = "by_hand", "Recorded by hand"
        IN_APP = "in_app", "Paid in the app"

    lease = models.ForeignKey(Lease, on_delete=models.PROTECT, related_name="payments")
    amount_hundredths = models.BigIntegerField()
    amount_currency = models.CharField(max_length=3)
    amount = MoneyAttribute()
    paid_on = models.DateField()
    method = models.CharField(max_length=16, choices=Method.choices)
    # For example the mobile money transaction ID or the bank reference.
    reference = models.CharField(max_length=100, blank=True)
    note = models.CharField(max_length=300, blank=True)
    channel = models.CharField(max_length=8, choices=Channel.choices, default=Channel.BY_HAND)
    client_id = _client_id()
    recorded_by = _recorded_by()

    class Meta:
        ordering = ("paid_on", "created_at")
        constraints = (
            models.CheckConstraint(
                condition=Q(amount_hundredths__gt=0), name="payment_amount_positive"
            ),
            _recorded_once("payment_recorded_once"),
        )

    def __str__(self):
        return f"{self.get_method_display()} {self.amount} on {self.paid_on}"


class Receipt(OrganisationOwnedModel):
    """The receipt of one payment, made with it. It keeps what it said when it was made,
    even if a later reversal changes the balance."""

    payment = models.OneToOneField(Payment, on_delete=models.PROTECT, related_name="receipt")
    number = models.CharField(max_length=24)
    # What the tenant owed on the lease after this payment; below zero, a credit.
    balance_after_hundredths = models.BigIntegerField()
    balance_after_currency = models.CharField(max_length=3)
    balance_after = MoneyAttribute()
    issued_on = models.DateField()

    class Meta:
        ordering = ("issued_on", "created_at")
        constraints = (
            models.UniqueConstraint(
                fields=("organisation", "number"), name="receipt_number_once_per_organisation"
            ),
        )

    def __str__(self):
        return self.number


class Reversal(OrganisationOwnedModel):
    """Undoes one invoice or one payment for its whole amount, with the reason, dated the
    day it is made. Each is reversed at most once; a reversal is never reversed."""

    invoice = models.OneToOneField(
        Invoice, on_delete=models.PROTECT, null=True, blank=True, related_name="reversal"
    )
    payment = models.OneToOneField(
        Payment, on_delete=models.PROTECT, null=True, blank=True, related_name="reversal"
    )
    reason = models.CharField(max_length=300)
    reversed_on = models.DateField()
    client_id = _client_id()
    recorded_by = _recorded_by()

    class Meta:
        ordering = ("reversed_on", "created_at")
        constraints = (
            models.CheckConstraint(
                condition=Q(invoice__isnull=False, payment__isnull=True)
                | Q(invoice__isnull=True, payment__isnull=False),
                name="reversal_undoes_one_record",
            ),
            models.CheckConstraint(condition=~Q(reason=""), name="reversal_has_reason"),
            _recorded_once("reversal_recorded_once"),
        )

    def __str__(self):
        return f"Reversal of {self.invoice or self.payment}"


class DocumentCounter(BaseModel):
    """The last number given to an organisation's invoices or receipts in a year."""

    organisation = models.ForeignKey(
        Organisation, on_delete=models.CASCADE, related_name="document_counters"
    )
    prefix = models.CharField(max_length=8)
    year = models.PositiveSmallIntegerField()
    last = models.PositiveIntegerField(default=0)

    class Meta:
        constraints = (
            models.UniqueConstraint(
                fields=("organisation", "prefix", "year"), name="document_counter_once"
            ),
        )

    def __str__(self):
        return f"{self.prefix}-{self.year}: {self.last}"
