"""The double-entry ledger: every money event as a transaction whose lines balance.

Kept on the server only. The database enforces the rules (see ledger migration 0002): a
transaction balances to zero, has at least two lines, gets its lines only while it is being
written, keeps one currency, and is never changed or deleted. A mistake is corrected by a
reversing transaction, at most once.
"""

from django.conf import settings
from django.db import models
from django.db.models import Q

from core.models import BaseModel
from core.money import MoneyAttribute
from ledger import chart
from organisations.models import Organisation


class Account(BaseModel):
    """One of an organisation's accounts, created on first use (see ledger.accounts)."""

    class Code(models.TextChoices):
        MONEY_RECEIVED = chart.MONEY_RECEIVED, "Money received"
        DEPOSITS_HELD = chart.DEPOSITS_HELD, "Deposits held"
        DEPOSIT_DEDUCTIONS = chart.DEPOSIT_DEDUCTIONS, "Deposit deductions kept"
        TENANTS_OWE = chart.TENANTS_OWE, "Tenants owe"
        RENT_INCOME = chart.RENT_INCOME, "Rent income"
        SERVICE_CHARGE_INCOME = chart.SERVICE_CHARGE_INCOME, "Service charge income"
        UTILITIES_INCOME = chart.UTILITIES_INCOME, "Utilities income"
        LATE_FEE_INCOME = chart.LATE_FEE_INCOME, "Late fee income"
        OTHER_INCOME = chart.OTHER_INCOME, "Other income"
        OPENING_BALANCES = chart.OPENING_BALANCES, "Opening balances"
        REPAIR_COSTS = chart.REPAIR_COSTS, "Repair costs"
        STAFF_COSTS = chart.STAFF_COSTS, "Staff wages"
        CLEANING_COSTS = chart.CLEANING_COSTS, "Cleaning costs"
        SECURITY_COSTS = chart.SECURITY_COSTS, "Security costs"
        UTILITY_COSTS = chart.UTILITY_COSTS, "Utilities paid"
        INSURANCE_COSTS = chart.INSURANCE_COSTS, "Insurance"
        TAXES_AND_FEES = chart.TAXES_AND_FEES, "Taxes and fees"
        OTHER_COSTS = chart.OTHER_COSTS, "Other costs"

    class Type(models.TextChoices):
        ASSET = "asset", "Asset"
        LIABILITY = "liability", "Liability"
        INCOME = "income", "Income"
        EQUITY = "equity", "Equity"
        EXPENSE = "expense", "Expense"

    organisation = models.ForeignKey(
        Organisation, on_delete=models.PROTECT, related_name="ledger_accounts"
    )
    code = models.CharField(max_length=32, choices=Code.choices)
    type = models.CharField(max_length=16, choices=Type.choices)

    class Meta:
        constraints = (
            models.UniqueConstraint(
                fields=("organisation", "code"), name="ledger_account_once_per_organisation"
            ),
        )

    def __str__(self):
        return self.get_code_display()


class LedgerTransaction(BaseModel):
    """One money event. `source` names the record that caused it: each is posted once."""

    class Kind(models.TextChoices):
        DEPOSIT_RECEIVED = "deposit_received", "Deposit received"
        DEPOSIT_DEDUCTION = "deposit_deduction", "Deposit deduction"
        DEPOSIT_REFUND = "deposit_refund", "Deposit refund"
        INVOICE = "invoice", "Invoice"
        CREDIT = "credit", "Credit"
        PAYMENT = "payment", "Payment"
        EXPENSE = "expense", "Expense"
        REVERSAL = "reversal", "Reversal"

    organisation = models.ForeignKey(
        Organisation, on_delete=models.PROTECT, related_name="ledger_transactions"
    )
    # The day the money moved, as people see it; created_at is when it was recorded.
    occurred_on = models.DateField()
    kind = models.CharField(max_length=32, choices=Kind.choices)
    currency = models.CharField(max_length=3)
    source_type = models.CharField(max_length=64, help_text='Model label, e.g. "tenancies.x".')
    source_id = models.CharField(max_length=64)
    reverses = models.OneToOneField(
        "self", on_delete=models.PROTECT, null=True, blank=True, related_name="reversal"
    )
    created_by = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.PROTECT, null=True, blank=True, related_name="+"
    )
    # The database transaction that wrote it, set by a trigger: lines are accepted only
    # from that same database transaction.
    db_transaction = models.BigIntegerField(null=True, editable=False)

    class Meta:
        ordering = ("occurred_on", "created_at")
        constraints = (
            models.UniqueConstraint(
                fields=("source_type", "source_id"), name="ledger_source_posted_once"
            ),
            models.CheckConstraint(
                condition=Q(kind="reversal", reverses__isnull=False)
                | (~Q(kind="reversal") & Q(reverses__isnull=True)),
                name="ledger_reversal_names_what_it_reverses",
            ),
        )
        indexes = (
            models.Index(fields=("organisation", "occurred_on"), name="ledger_tx_by_organisation"),
        )

    def __str__(self):
        return f"{self.get_kind_display()} on {self.occurred_on}"


class LedgerLine(BaseModel):
    """One side of a transaction: debits are positive, credits negative. The lease, tenant,
    unit and building are those of the moment, so later changes never rewrite history."""

    transaction = models.ForeignKey(
        LedgerTransaction, on_delete=models.PROTECT, related_name="lines"
    )
    account = models.ForeignKey(Account, on_delete=models.PROTECT, related_name="lines")
    amount_hundredths = models.BigIntegerField()
    amount_currency = models.CharField(max_length=3)
    amount = MoneyAttribute()
    lease = models.ForeignKey(
        "tenancies.Lease", on_delete=models.PROTECT, null=True, blank=True, related_name="+"
    )
    tenant = models.ForeignKey(
        "tenancies.Tenant", on_delete=models.PROTECT, null=True, blank=True, related_name="+"
    )
    unit = models.ForeignKey(
        "properties.Unit", on_delete=models.PROTECT, null=True, blank=True, related_name="+"
    )
    building = models.ForeignKey(
        "properties.Building", on_delete=models.PROTECT, null=True, blank=True, related_name="+"
    )

    class Meta:
        constraints = (
            models.CheckConstraint(
                condition=~Q(amount_hundredths=0), name="ledger_line_amount_not_zero"
            ),
        )
        indexes = (
            models.Index(fields=("account", "lease"), name="ledger_line_by_lease"),
            models.Index(fields=("account", "tenant"), name="ledger_line_by_tenant"),
            models.Index(fields=("account", "unit"), name="ledger_line_by_unit"),
            models.Index(fields=("account", "building"), name="ledger_line_by_building"),
        )

    def __str__(self):
        return f"{self.account} {self.amount}"
