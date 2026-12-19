"""The money of an import row: the deposit received and what the tenant owed before. Both
are recorded by the services that record them by hand, posted to the ledger and audited."""

from django.utils.translation import gettext_lazy as _
from rest_framework.exceptions import ValidationError

from billing import dates, recording
from billing.models import Invoice
from billing.serializers import InvoiceSerializer
from core.fields import MoneyField
from imports.stages import RowProblem, problem, renamed, saved
from tenancies import deposits
from tenancies.deposit_serializers import DepositEntrySerializer
from tenancies.models import DepositEntry

# The row's name for the fields of each record; "lease" is the row itself.
DEPOSIT_FIELDS = {"amount": "deposit_paid", "entry_date": "start_date", "lease": None}
BALANCE_FIELDS = {"amount": "balance_owed", "due_date": "balance_due_date", "lease": None}

POSITIVE = _("Enter an amount above zero.")


def _record_deposit(run, serializer):
    serializer.is_valid(raise_exception=True)
    return deposits.record(run.request, run.actor, serializer)


def deposit_for(run, row, lease):
    """The deposit received, dated the lease start (today for a lease starting later)."""
    if row.get("deposit_paid") is None:
        return
    serializer = DepositEntrySerializer(
        data={
            "lease": lease.pk,
            "kind": DepositEntry.Kind.RECEIVED,
            "amount": row["deposit_paid"],
            "entry_date": min(lease.start_date, dates.made_day()),
        },
        context=run.context(),
    )
    saved(DEPOSIT_FIELDS, lambda: _record_deposit(run, serializer))
    run.counts["deposits"] += 1


def _add_balance(run, serializer):
    serializer.is_valid(raise_exception=True)
    return recording.add_charge(run.request, run.actor, serializer)


def balance_for(run, row, lease):
    """What the tenant owed before: an opening balance, due on the import day unless the
    row says otherwise."""
    if row.get("balance_owed") is None:
        return
    serializer = InvoiceSerializer(
        data={
            "lease": lease.pk,
            "kind": Invoice.Kind.OPENING_BALANCE,
            "amount": row["balance_owed"],
            "due_date": row.get("balance_due_date") or dates.made_day(),
        },
        context=run.context(),
    )
    saved(BALANCE_FIELDS, lambda: _add_balance(run, serializer))
    run.counts["opening_balances"] += 1


def check_balance(run, row):
    """The balance of a row whose lease could not be made (the deposit is one of the lease
    terms, checked with them)."""
    if row.get("balance_owed") is None:
        return
    field = MoneyField(currency=run.organisation.country.currency)
    try:
        amount = field.run_validation(row["balance_owed"])
    except ValidationError as exc:
        raise RowProblem(renamed({"balance_owed": exc.detail}, {})) from None
    if amount.hundredths <= 0:
        raise problem("balance_owed", POSITIVE, "amount_not_positive")
