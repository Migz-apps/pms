"""Audit events for expenses: each one and each reversal is a money event, with its amount,
its status and the ledger transaction it was posted as. Notes and reasons are recorded as
"hidden"."""

from audit import actions
from audit.models import PaymentStatus
from audit.services import changes_between, record

HIDDEN = "hidden"
PERSONAL = frozenset({"note", "reason"})


def _text(value):
    return None if value is None else str(value)


def snapshot(expense):
    return {
        "building": _text(expense.building_id),
        "unit": _text(expense.unit_id),
        "repair": _text(expense.repair_id),
        "category": expense.category,
        "paid_on": _text(expense.paid_on),
        "method": expense.method,
        "paid_to": expense.paid_to,
        "note": expense.note,
        "reverses": _text(expense.reverses_id),
        "reason": expense.reason,
    }


def money_event(request, expense, posted):
    """An expense or a reversal of one, as it was posted to the ledger."""
    reversed_ = expense.reverses_id is not None
    changes = changes_between({}, snapshot(expense))
    changes = {
        field: [HIDDEN if value else value for value in values] if field in PERSONAL else values
        for field, values in changes.items()
    }
    changes["ledger_transaction"] = [None, str(posted.pk)]
    record(
        actions.EXPENSE_REVERSED if reversed_ else actions.EXPENSE_RECORDED,
        target=expense,
        organisation=expense.organisation,
        request=request,
        changes=changes,
        amount=expense.amount,
        payment_status=PaymentStatus.REVERSED if reversed_ else PaymentStatus.RECORDED,
    )


def photo(request, expense_photo, *, added):
    values = {"expense": _text(expense_photo.expense_id)}
    record(
        actions.EXPENSE_PHOTO_ADDED if added else actions.EXPENSE_PHOTO_DELETED,
        target=expense_photo,
        organisation=expense_photo.expense.organisation,
        request=request,
        changes=changes_between({}, values) if added else changes_between(values, {}),
    )
