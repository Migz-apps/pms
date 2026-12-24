"""Expenses: money the landlord paid out, for one building or unit or for all buildings,
each posted to the ledger in the transaction that records it, to the account of its
category. Never changed or deleted (the database refuses it, see migration 0002): a mistake
is undone by a reversal, a new expense naming the one it undoes, as with deposits. Photos of
the receipt can be added and removed online."""

import uuid

from django.conf import settings
from django.db import models
from django.db.models import Q

from billing.models import Payment
from core.money import MoneyAttribute
from maintenance.models import RepairRequest
from organisations.models import OrganisationOwnedModel
from properties.models import Building, Unit


class Expense(OrganisationOwnedModel):
    # One ledger account per category (ledger.chart.EXPENSE_ACCOUNTS).
    class Category(models.TextChoices):
        REPAIRS = "repairs", "Repairs"
        STAFF = "staff", "Staff wages"
        CLEANING = "cleaning", "Cleaning"
        SECURITY = "security", "Security"
        UTILITIES = "utilities", "Utilities"
        INSURANCE = "insurance", "Insurance"
        TAXES_AND_FEES = "taxes_and_fees", "Taxes and fees"
        OTHER = "other", "Other"

    # None: a cost of every building, such as an accountant.
    building = models.ForeignKey(
        Building, on_delete=models.PROTECT, null=True, blank=True, related_name="expenses"
    )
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
            models.CheckConstraint(
                condition=Q(unit__isnull=True) | Q(building__isnull=False),
                name="expense_unit_has_building",
            ),
        )

    def __str__(self):
        prefix = "Reversal of " if self.reverses_id else ""
        return f"{prefix}{self.get_category_display()} {self.amount} on {self.paid_on}"


def _photo_path(photo, filename):
    # Random names: the uploaded file name is never kept.
    return f"expense-photos/{photo.organisation_id}/{uuid.uuid4().hex}.jpg"


class ExpensePhoto(OrganisationOwnedModel):
    """A photo of an expense's receipt, stored re-encoded without its metadata in two sizes.
    Only owners and managers fetch the files."""

    expense = models.ForeignKey(Expense, on_delete=models.CASCADE, related_name="photos")
    image = models.FileField(upload_to=_photo_path)
    thumbnail = models.FileField(upload_to=_photo_path)
    width = models.PositiveIntegerField()
    height = models.PositiveIntegerField()
    position = models.PositiveSmallIntegerField(default=0)
    uploaded_by = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True, related_name="+"
    )

    class Meta:
        ordering = ("position", "created_at")

    def __str__(self):
        return f"Receipt photo of {self.expense}"
