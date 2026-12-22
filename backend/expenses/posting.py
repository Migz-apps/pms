"""How expenses are posted to the ledger, in the transaction that saves them."""

from ledger.chart import EXPENSE_ACCOUNTS, MONEY_RECEIVED
from ledger.models import LedgerTransaction
from ledger.posting import Line, post, posted_for, reverse


def post_expense(expense, user=None):
    """Money paid out, as a cost of its category for its building and unit."""
    place = {"building": expense.building, "unit": expense.unit}
    return post(
        organisation=expense.organisation,
        occurred_on=expense.paid_on,
        kind=LedgerTransaction.Kind.EXPENSE,
        source=expense,
        lines=[
            Line(EXPENSE_ACCOUNTS[expense.category], expense.amount, **place),
            Line(MONEY_RECEIVED, -expense.amount, **place),
        ],
        created_by=user,
    )


def post_reversal(reversal, user=None):
    """The exact opposite of what the expense posted."""
    return reverse(
        posted_for(reversal.reverses),
        occurred_on=reversal.paid_on,
        source=reversal,
        created_by=user,
    )
