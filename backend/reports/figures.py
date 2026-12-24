"""The figures of reports and statements, summed from the ledger so every one can be proven.

Charges count on the day they were issued (as posted), net of credits and reversals; money
in is what tenants paid, net of reversed payments; money out is what expenses cost, net of
their reversals. Deposits are held, not earned: only the deductions kept count as income.
Opening balances were owed before the platform and are never counted as charged income.
"""

from dataclasses import dataclass

from django.db.models import Case, F, Q, Sum, When
from django.db.models.functions import Coalesce

from core.money import Money
from expenses.models import Expense
from ledger import chart
from ledger.models import Account, LedgerLine, LedgerTransaction
from ledger.posting import organisation_currency

# Each income account as the kind of charge it holds, in the order reports show them.
INCOME_KINDS = {
    **{account: kind for kind, account in chart.INVOICE_INCOME.items()},
    chart.DEPOSIT_DEDUCTIONS: "deposit_deductions",
}
INCOME_KINDS.pop(chart.OPENING_BALANCES)
EXPENSE_CATEGORIES = {account: category for category, account in chart.EXPENSE_ACCOUNTS.items()}

PAYMENT = LedgerTransaction.Kind.PAYMENT
REVERSAL = LedgerTransaction.Kind.REVERSAL
# A payment, or the reversal of one.
IS_PAYMENT = Q(transaction__kind=PAYMENT) | Q(
    transaction__kind=REVERSAL, transaction__reverses__kind=PAYMENT
)


def _lines(organisation, period):
    lines = LedgerLine.objects.filter(transaction__organisation=organisation)
    if period.building is not None:
        lines = lines.filter(building=period.building)
    return lines


def _in_period(period):
    return Q(transaction__occurred_on__gte=period.start, transaction__occurred_on__lte=period.end)


def _sum(condition, sign=1):
    return Coalesce(Sum(Case(When(condition, then=F("amount_hundredths") * sign), default=0)), 0)


@dataclass(frozen=True)
class IncomeAndExpenses:
    currency: str
    charged: dict  # Kind -> Money, in INCOME_KINDS order, only kinds with an amount.
    received: Money
    paid_out: dict  # Category -> Money, in EXPENSE_ACCOUNTS order, only those with an amount.

    def _total(self, amounts):
        return sum(amounts.values(), Money.zero(self.currency))

    @property
    def charged_total(self):
        return self._total(self.charged)

    @property
    def paid_out_total(self):
        return self._total(self.paid_out)

    @property
    def net(self):
        """Money in less money out."""
        return self.received - self.paid_out_total


def income_and_expenses(organisation, period):
    currency = organisation_currency(organisation)
    lines = _lines(organisation, period).filter(_in_period(period))
    by_account = dict(
        lines.filter(account__type__in=(Account.Type.INCOME, Account.Type.EXPENSE))
        .values_list("account__code")
        .annotate(total=Sum("amount_hundredths"))
    )
    received = lines.filter(IS_PAYMENT, account__code=chart.MONEY_RECEIVED).aggregate(
        total=Coalesce(Sum("amount_hundredths"), 0)
    )["total"]
    # Income is credited (negative); expenses debited (positive).
    charged = {
        kind: Money(-by_account[account], currency)
        for account, kind in INCOME_KINDS.items()
        if by_account.get(account)
    }
    paid_out = {
        category: Money(by_account[account], currency)
        for account, category in EXPENSE_CATEGORIES.items()
        if by_account.get(account)
    }
    return IncomeAndExpenses(currency, charged, Money(received, currency), paid_out)


@dataclass(frozen=True)
class LeaseRow:
    """What one lease's tenant owed and paid over the period (all Money)."""

    lease_id: str
    owed_at_start: Money
    charged: Money
    received: Money
    owed_at_end: Money
    deposit_held: Money


def lease_rows(organisation, period):
    """One row per lease with something owed, charged, paid or held as a deposit."""
    currency = organisation_currency(organisation)
    owe = Q(account__code=chart.TENANTS_OWE)
    before = Q(transaction__occurred_on__lt=period.start)
    during = _in_period(period)
    rows = (
        _lines(organisation, period)
        .filter(
            lease__isnull=False,
            account__code__in=(chart.TENANTS_OWE, chart.DEPOSITS_HELD),
            transaction__occurred_on__lte=period.end,
        )
        .values("lease_id")
        .annotate(
            start=_sum(owe & before),
            charged=_sum(owe & during & ~IS_PAYMENT),
            received=_sum(owe & during & IS_PAYMENT, -1),
            held=_sum(Q(account__code=chart.DEPOSITS_HELD), -1),
        )
        .order_by("lease_id")
    )
    found = []
    for row in rows:
        amounts = (row["start"], row["charged"], row["received"], row["held"])
        if not any(amounts):
            continue
        end = row["start"] + row["charged"] - row["received"]
        found.append(
            LeaseRow(
                str(row["lease_id"]),
                *(Money(value, currency) for value in amounts[:3]),
                Money(end, currency),
                Money(row["held"], currency),
            )
        )
    return found


def expenses_of(organisation, period):
    """The expenses paid in the period, reversals included, oldest first."""
    expenses = Expense.objects.filter(
        organisation=organisation, paid_on__gte=period.start, paid_on__lte=period.end
    ).select_related("building", "unit")
    if period.building is not None:
        expenses = expenses.filter(building=period.building)
    return list(expenses.order_by("paid_on", "created_at"))
