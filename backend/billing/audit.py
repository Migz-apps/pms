"""Audit events for billing: every invoice, payment and reversal is a money event, with its
amount, its status and the ledger transaction it was posted as. Notes, references and
reasons are recorded as "hidden"."""

from audit import actions
from audit.models import PaymentStatus
from audit.services import changes_between, record
from billing.models import Invoice, Payment, Reversal

HIDDEN = "hidden"
PERSONAL = frozenset({"note", "reference", "reason"})


def _text(value):
    return None if value is None else str(value)


def snapshot(instance):
    """The audited fields of a billing record, as JSON-ready values."""
    if isinstance(instance, Invoice):
        return {
            "lease": _text(instance.lease_id),
            "kind": instance.kind,
            "number": instance.number,
            "due_date": _text(instance.due_date),
            "period_start": _text(instance.period_start),
            "period_end": _text(instance.period_end),
            "note": instance.note,
            "credits": _text(instance.credits_id),
            "late_fee_for": _text(instance.late_fee_for_id),
        }
    if isinstance(instance, Payment):
        return {
            "lease": _text(instance.lease_id),
            "paid_on": _text(instance.paid_on),
            "method": instance.method,
            "reference": instance.reference,
            "note": instance.note,
            "channel": instance.channel,
        }
    return {
        "invoice": _text(instance.invoice_id),
        "payment": _text(instance.payment_id),
        "reason": instance.reason,
    }


def _hidden(changes):
    return {
        field: [HIDDEN if value else value for value in values] if field in PERSONAL else values
        for field, values in changes.items()
    }


def money_event(request, instance, posted):
    """An invoice, a payment or a reversal of either, as it was posted to the ledger."""
    if isinstance(instance, Reversal):
        target = instance.invoice or instance.payment
        action = (
            actions.INVOICE_REVERSED
            if instance.invoice_id is not None
            else actions.PAYMENT_REVERSED
        )
        amount, status = target.amount, PaymentStatus.REVERSED
    else:
        action = (
            actions.INVOICE_ISSUED if isinstance(instance, Invoice) else actions.PAYMENT_RECORDED
        )
        amount, status = instance.amount, PaymentStatus.RECORDED
    changes = changes_between({}, snapshot(instance))
    changes["ledger_transaction"] = [None, str(posted.pk)]
    record(
        action,
        target=instance,
        organisation=instance.organisation,
        request=request,
        changes=_hidden(changes),
        amount=amount,
        payment_status=status,
    )
