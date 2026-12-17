"""Audit events for tenants, leases, deposit entries and lease documents. Personal values
(names, contacts, notes, reasons) are recorded as "hidden": the audit trail shows that they
changed, never what they are."""

from audit import actions
from audit.models import PaymentStatus
from audit.services import changes_between, record
from tenancies.models import DepositEntry, Lease, LeaseDocument, Tenant

HIDDEN = "hidden"
PERSONAL = frozenset({"full_name", "phone", "email", "notes", "reason"})

# Deposit entries are money events: see deposit().
ACTIONS = {
    Tenant: (actions.TENANT_CREATED, actions.TENANT_UPDATED, actions.TENANT_DELETED),
    Lease: (actions.LEASE_CREATED, actions.LEASE_UPDATED, actions.LEASE_DELETED),
    LeaseDocument: (actions.LEASE_DOCUMENT_ADDED, None, actions.LEASE_DOCUMENT_DELETED),
}


def _text(value):
    return None if value is None else str(value)


def _money(value):
    return None if value is None else value.as_api()


def snapshot(instance):
    """The audited fields of a record, as JSON-ready values (personal ones included: they
    are hidden when the event is written)."""
    if isinstance(instance, Tenant):
        return {
            "full_name": instance.full_name,
            "phone": instance.phone,
            "email": instance.email,
            "notes": instance.notes,
            "user": _text(instance.user_id),
            "archived": instance.archived_at is not None,
        }
    if isinstance(instance, Lease):
        return {
            "unit": _text(instance.unit_id),
            "tenant": _text(instance.tenant_id),
            "start_date": _text(instance.start_date),
            "end_date": _text(instance.end_date),
            "rent": _money(instance.rent),
            "rent_period_months": instance.rent_period_months,
            "due_day": instance.due_day,
            "deposit": _money(instance.deposit),
            "notice_days": instance.notice_days,
            "late_fee_kind": instance.late_fee_kind,
            "late_fee_amount": _money(instance.late_fee_amount),
            "late_fee_percent": _text(instance.late_fee_percent),
            "late_fee_grace_days": instance.late_fee_grace_days,
            "ended_on": _text(instance.ended_on),
            "acknowledged": instance.acknowledged_at is not None,
        }
    if isinstance(instance, DepositEntry):
        return {
            "lease": _text(instance.lease_id),
            "kind": instance.kind,
            "entry_date": _text(instance.entry_date),
            "reason": instance.reason,
            "reverses": _text(instance.reverses_id),
        }
    return {"lease": _text(instance.lease_id), "kind": instance.kind, "pages": instance.pages}


def _hidden(changes):
    return {
        field: [HIDDEN if value else value for value in values] if field in PERSONAL else values
        for field, values in changes.items()
    }


def _record(action, request, instance, changes, **money):
    record(
        action,
        target=instance,
        organisation=instance.organisation,
        request=request,
        changes=_hidden(changes),
        **money,
    )


def created(request, instance):
    _record(ACTIONS[type(instance)][0], request, instance, changes_between({}, snapshot(instance)))


def deposit(request, entry, posted):
    """A deposit entry or its reversal: a money event, with its amount, its status and the
    ledger transaction it was posted as."""
    reversal = entry.kind == DepositEntry.Kind.REVERSAL
    changes = changes_between({}, snapshot(entry))
    changes["ledger_transaction"] = [None, str(posted.pk)]
    _record(
        actions.DEPOSIT_REVERSED if reversal else actions.DEPOSIT_RECORDED,
        request,
        entry,
        changes,
        amount=entry.amount,
        payment_status=PaymentStatus.REVERSED if reversal else PaymentStatus.RECORDED,
    )


def updated(request, instance, before):
    """Returns the changes recorded ({} when nothing changed)."""
    changes = changes_between(before, snapshot(instance))
    if changes:
        _record(ACTIONS[type(instance)][1], request, instance, changes)
    return changes


def deleted(request, instance):
    """Call before deleting: the record's ID is cleared once it is gone."""
    _record(ACTIONS[type(instance)][2], request, instance, changes_between(snapshot(instance), {}))


def event(action, request, instance, changes=None):
    """Any other audited action on a record (linking, acknowledging, invitations)."""
    _record(action, request, instance, changes or {})
