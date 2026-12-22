"""Audit events for repairs: each action is recorded against its repair, so the audit log
shows a repair's whole history. A worker's phone number is recorded as "hidden"."""

from audit import actions
from audit.services import changes_between, record
from maintenance.models import RepairUpdate

Kind = RepairUpdate.Kind

ACTIONS = {
    Kind.REPORTED: actions.REPAIR_REPORTED,
    Kind.CHANGED: actions.REPAIR_CHANGED,
    Kind.ASSIGNED: actions.REPAIR_ASSIGNED,
    Kind.STARTED: actions.REPAIR_STARTED,
    Kind.DONE: actions.REPAIR_DONE,
    Kind.CONFIRMED: actions.REPAIR_CONFIRMED,
    Kind.NOT_FIXED: actions.REPAIR_NOT_FIXED,
    Kind.CANCELLED: actions.REPAIR_CANCELLED,
    Kind.NOTE: actions.REPAIR_NOTE_ADDED,
}

HIDDEN = "hidden"


def _text(value):
    return None if value is None else str(value)


def snapshot(repair):
    """The fields a repair's details are made of, as JSON-ready values."""
    return {
        "building": _text(repair.building_id),
        "unit": _text(repair.unit_id),
        "lease": _text(repair.lease_id),
        "category": repair.category,
        "urgency": repair.urgency,
        "description": repair.description,
        "may_enter": repair.may_enter,
        "visit_times": repair.visit_times,
    }


def _update_values(update):
    values = {"status": update.repair.status, "note": update.note}
    if update.kind == Kind.ASSIGNED:
        values |= {
            "assignee": _text(update.assignee_id),
            "worker_name": update.worker_name,
            "worker_phone": HIDDEN if update.repair.worker_phone else None,
        }
    if update.kind == Kind.CONFIRMED:
        values["rating"] = update.rating
    if update.kind == Kind.CHANGED:
        return update.changes
    if update.kind == Kind.REPORTED:
        values |= snapshot(update.repair)
    return changes_between({}, values)


def action(request, update):
    record(
        ACTIONS[update.kind],
        target=update.repair,
        organisation=update.repair.organisation,
        request=request,
        changes=_update_values(update),
    )


def photo(request, repair_photo, *, added):
    values = {"repair": _text(repair_photo.repair_id), "stage": repair_photo.stage}
    record(
        actions.REPAIR_PHOTO_ADDED if added else actions.REPAIR_PHOTO_DELETED,
        target=repair_photo,
        organisation=repair_photo.repair.organisation,
        request=request,
        changes=changes_between({}, values) if added else changes_between(values, {}),
    )
