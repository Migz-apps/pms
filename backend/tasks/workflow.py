"""Which action each person may take on a task, from which status, and where it leads.

The phone mirrors these rules (app/lib/data/models/task.dart); both are tested with
tests/workflow_cases.json: change them together.
"""

from django.utils.translation import gettext_lazy as _
from rest_framework.exceptions import PermissionDenied, ValidationError

from organisations.roles import Permission
from tasks.models import Status, TaskUpdate

Kind = TaskUpdate.Kind

# How a person relates to a task; one person can be both.
MANAGER = "manager"
ASSIGNEE = "assignee"

# Per action and person: the statuses it can start from, each with the status it leads to.
MOVES = {
    Kind.CHANGED: {MANAGER: {Status.OPEN: Status.OPEN}},
    Kind.DONE: {MANAGER: {Status.OPEN: Status.DONE}, ASSIGNEE: {Status.OPEN: Status.DONE}},
    Kind.REOPENED: {MANAGER: {Status.DONE: Status.OPEN}},
    Kind.CANCELLED: {MANAGER: {Status.OPEN: Status.CANCELLED}},
}

# Actions that need a note saying why.
NEEDS_NOTE = frozenset({Kind.REOPENED, Kind.CANCELLED})


def roles_of(task, user, membership=None):
    """How `user` relates to `task`. `membership` is theirs in the task's organisation."""
    roles = set()
    if membership is not None and membership.can(Permission.MANAGE_TASKS):
        roles.add(MANAGER)
    if task.assignee_id == user.pk:
        roles.add(ASSIGNEE)
    return roles


def next_status(kind, status, roles):
    """The status `kind` leads to from `status` for someone with `roles`, or None when it is
    not allowed."""
    for role in roles:
        target = MOVES.get(kind, {}).get(role, {}).get(status)
        if target is not None:
            return target
    return None


def check(kind, status, roles):
    """The status the action leads to. Refused when the person may never take it on this
    task, or when the task's status no longer allows it (an action made offline after
    someone else finished or cancelled the task)."""
    target = next_status(kind, status, roles)
    if target is not None:
        return target
    if not set(MOVES.get(kind, {})) & set(roles):
        raise PermissionDenied(
            _("You cannot do this on this task."), code="task_action_not_allowed"
        )
    raise ValidationError(
        {"kind": _("This task has moved on since. Open it again to see where it stands.")},
        code="task_status_changed",
    )
