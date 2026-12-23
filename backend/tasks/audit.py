"""Audit events for tasks: each action is recorded against its task, so the audit log shows a
task's whole history."""

from audit import actions
from audit.services import changes_between, record
from tasks.models import TaskUpdate

Kind = TaskUpdate.Kind

ACTIONS = {
    Kind.CREATED: actions.TASK_CREATED,
    Kind.CHANGED: actions.TASK_CHANGED,
    Kind.DONE: actions.TASK_DONE,
    Kind.REOPENED: actions.TASK_REOPENED,
    Kind.CANCELLED: actions.TASK_CANCELLED,
}


def _text(value):
    return None if value is None else str(value)


def snapshot(task):
    """The fields a task's details are made of, as JSON-ready values."""
    return {
        "building": _text(task.building_id),
        "unit": _text(task.unit_id),
        "title": task.title,
        "details": task.details,
        "assignee": _text(task.assignee_id),
        "due_on": _text(task.due_on),
        "photo_needed": task.photo_needed,
    }


def action(request, update):
    if update.kind == Kind.CHANGED:
        changes = update.changes
    else:
        values = {"status": update.task.status, "note": update.note}
        if update.kind == Kind.CREATED:
            values |= snapshot(update.task)
        changes = changes_between({}, values)
    record(
        ACTIONS[update.kind],
        target=update.task,
        organisation=update.task.organisation,
        request=request,
        changes=changes,
    )


def photo(request, task_photo, *, added):
    values = {"task": _text(task_photo.task_id)}
    record(
        actions.TASK_PHOTO_ADDED if added else actions.TASK_PHOTO_DELETED,
        target=task_photo,
        organisation=task_photo.task.organisation,
        request=request,
        changes=changes_between({}, values) if added else changes_between(values, {}),
    )
