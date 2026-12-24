"""Which change events become notifications, and for whom (the table agreed in step 11).

Nobody hears about their own action, except an offline change of theirs that was refused.
Changes to buildings, units, floors, photos and tenant records notify nobody. A lease's
tenant hears as "tenant", the organisation's owners and managers as "manager", so the phone
can word it for each.
"""

from billing.models import Invoice
from billing.position import position_of
from billing.serializers import MANUAL_KINDS
from notifications import repair_rules, task_rules
from notifications.kinds import Kind
from notifications.services import notify
from notifications.values import about_lease, label_of, repair_place_of
from organisations.models import TenantRequest
from sync.models import ChangeEvent
from tenancies.models import DepositEntry
from tenancies.services import KEY_TERMS

CREATED, UPDATED, REJECTED = ChangeEvent.Kind.CREATED, ChangeEvent.Kind.UPDATED, "rejected"
TENANT, MANAGER = "tenant", "manager"
# Deposit entries whose reason the tenant sees (as in the tenant's lease view).
SHOWN_REASONS = (DepositEntry.Kind.DEDUCTION, DepositEntry.Kind.REVERSAL)


def on_change(event, record, recipients):
    """Registered in sync.events.LISTENERS (notifications.apps)."""
    if record is None:
        return
    if event.kind == REJECTED:
        _change_refused(event, record)
        return
    rule = RULES.get(event.entity)
    if rule is not None:
        rule(event, record, [pk for pk in recipients if pk != event.actor_id])


def _send(event, lease, kind, people, values, target, audience):
    notify(
        people,
        kind,
        {**about_lease(lease), **values, "audience": audience},
        organisation_id=lease.organisation_id,
        target=target,
        event=event,
    )


def _split(lease, others):
    """(the tenant, if told; the owners and managers told)."""
    tenant_user = lease.tenant.user_id
    tenant = [tenant_user] if tenant_user in others else []
    return tenant, [pk for pk in others if pk != tenant_user]


def _both(event, lease, kind, others, values, target):
    tenant, managers = _split(lease, others)
    _send(event, lease, kind, tenant, values, target, TENANT)
    _send(event, lease, kind, managers, values, target, MANAGER)


def _invoice(event, invoice, others):
    if event.kind != CREATED or invoice.kind == Invoice.Kind.CREDIT:
        return
    lease = invoice.lease
    values = {
        "charge_kind": invoice.kind,
        "amount": invoice.amount.as_api(),
        "due_date": invoice.due_date,
        "number": invoice.number,
    }
    tenant, managers = _split(lease, others)
    target = ("leases", lease.pk)
    # A charge credit already covers is paid in advance: nothing to tell the tenant.
    outstanding = position_of(lease).outstanding_of(str(invoice.pk))
    if outstanding is not None and outstanding.hundredths > 0:
        _send(event, lease, Kind.CHARGE_ISSUED, tenant, values, target, TENANT)
    # Rent invoices, late fees and credits are made by the server: routine, not news for
    # owners and managers. A charge someone else added by hand is.
    if event.actor_id is not None and invoice.kind in MANUAL_KINDS:
        _send(event, lease, Kind.CHARGE_ISSUED, managers, values, target, MANAGER)


def _payment(event, payment, others):
    if event.kind != CREATED:
        return
    values = {
        "amount": payment.amount.as_api(),
        "paid_on": payment.paid_on,
        "method": payment.method,
    }
    _both(event, payment.lease, Kind.PAYMENT_RECORDED, others, values, ("payments", payment.pk))


def _reversal(event, reversal, others):
    if event.kind != CREATED:
        return
    record = reversal.invoice or reversal.payment
    values = {
        "reversed": "invoice" if reversal.invoice_id else "payment",
        "amount": record.amount.as_api(),
        "reason": reversal.reason,
    }
    if reversal.invoice_id:
        values |= {"charge_kind": record.kind, "number": record.number}
    _both(event, record.lease, Kind.RECORD_REVERSED, others, values, ("leases", record.lease_id))


def _deposit(event, entry, others):
    if event.kind != CREATED:
        return
    values = {"entry_kind": entry.kind, "amount": entry.amount.as_api()}
    if entry.kind in SHOWN_REASONS:
        values["reason"] = entry.reason
    _both(event, entry.lease, Kind.DEPOSIT_RECORDED, others, values, ("leases", entry.lease_id))


def _expense(event, expense, others):
    """Money paid out: only owners and managers are among `others`, never tenants or staff."""
    if event.kind != CREATED:
        return
    values = {
        "amount": expense.amount.as_api(),
        "paid_on": expense.paid_on,
        "method": expense.method,
        "category": expense.category,
        # Empty for a cost of every building.
        "place": "" if expense.building_id is None else repair_place_of(expense),
        "organisation_name": expense.organisation.name,
    }
    if expense.repair_id is not None:
        values["repair_category"] = expense.repair.category
    kind = Kind.EXPENSE_RECORDED
    if expense.reverses_id is not None:
        kind = Kind.RECORD_REVERSED
        values |= {"reversed": "expense", "reason": expense.reason}
    target = (
        ("repair_requests", expense.repair_id)
        if expense.repair_id is not None
        # A reversal leads to the expense it undoes, where both show.
        else ("expenses", expense.reverses_id or expense.pk)
    )
    notify(
        others,
        kind,
        {**values, "audience": MANAGER},
        organisation_id=expense.organisation_id,
        target=target,
        event=event,
    )


def _lease(event, lease, others):
    tenant, managers = _split(lease, others)
    target = ("leases", lease.pk)
    fields = set(event.fields)
    if event.kind == CREATED:
        _send(event, lease, Kind.LEASE_TO_CONFIRM, tenant, {}, target, TENANT)
    elif event.kind != UPDATED:
        return
    elif "acknowledged" in fields and lease.acknowledged_at is not None:
        _send(event, lease, Kind.LEASE_CONFIRMED, managers, {}, target, MANAGER)
    elif "ended_on" in fields and lease.ended_on is not None:
        _send(event, lease, Kind.LEASE_ENDED, tenant, {"ended_on": lease.ended_on}, target, TENANT)
    elif fields & set(KEY_TERMS) and lease.acknowledged_at is None:
        _send(event, lease, Kind.LEASE_TO_CONFIRM, tenant, {}, target, TENANT)


def _membership(event, membership, others):
    if event.kind == CREATED and event.actor_id == membership.user_id:
        # They accepted an invitation: the owners and managers (the others) are told.
        notify(
            list(others),
            Kind.MEMBER_JOINED,
            {"name": membership.user.full_name, "role": membership.role},
            organisation_id=membership.organisation_id,
            target=("memberships", membership.pk),
            event=event,
        )
        return
    if membership.user_id not in others:
        return
    if event.kind == CREATED:
        change = "added"
    elif event.kind == UPDATED and "role" in event.fields:
        change = "role_changed"
    elif event.kind == UPDATED and "buildings" in event.fields:
        change = "buildings_changed"
    else:
        return
    notify(
        [membership.user_id],
        Kind.MEMBERSHIP_CHANGED,
        {
            "change": change,
            "role": membership.role,
            "organisation_name": membership.organisation.name,
        },
        organisation_id=membership.organisation_id,
        target=("organisations", membership.organisation_id),
        event=event,
    )


def _tenant_request(event, tenant_request, others):
    values = {"organisation_name": tenant_request.organisation.name}
    target = ("tenant_requests", tenant_request.pk)
    if event.kind == CREATED:
        kind, people = Kind.JOIN_REQUEST_RECEIVED, others
        values |= {"name": tenant_request.user.full_name, "message": tenant_request.message}
    elif tenant_request.status in (TenantRequest.Status.ACCEPTED, TenantRequest.Status.DECLINED):
        kind, people = Kind.JOIN_REQUEST_DECIDED, [tenant_request.user_id]
        values["accepted"] = tenant_request.status == TenantRequest.Status.ACCEPTED
    else:
        return
    organisation_id = tenant_request.organisation_id
    notify(people, kind, values, organisation_id=organisation_id, target=target, event=event)


def _landlord_application(event, application, others):
    approved = application.status == application.Status.APPROVED
    values = {"approved": approved}
    if not approved:
        values["reason"] = application.rejection_reason
    notify([application.user_id], Kind.LANDLORD_DECIDED, values, event=event)


def _change_refused(event, record):
    if event.actor_id is None:
        return
    notify(
        [event.actor_id],
        Kind.CHANGE_REFUSED,
        {"entity": event.entity, "label": label_of(record), "fields": event.fields},
        organisation_id=event.organisation_id,
        target=(event.entity, event.record_id),
        event=event,
    )


RULES = {
    "invoices": _invoice,
    "payments": _payment,
    "reversals": _reversal,
    "deposit_entries": _deposit,
    "leases": _lease,
    "memberships": _membership,
    "tenant_requests": _tenant_request,
    "landlord_applications": _landlord_application,
    "repair_updates": repair_rules.on_update,
    "repair_photos": repair_rules.on_photo,
    "task_updates": task_rules.on_update,
    "expenses": _expense,
}
