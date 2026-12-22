"""Which action each person may take on a repair, from which status, and where it leads.

The phone mirrors these rules (app/lib/data/models/repair.dart); both are tested with
tests/workflow_cases.json: change them together.
"""

from django.utils.translation import gettext_lazy as _
from rest_framework.exceptions import PermissionDenied, ValidationError

from maintenance.models import RepairUpdate, Status
from organisations.roles import Permission

Kind = RepairUpdate.Kind

# How a person relates to a repair; one person can be several.
MANAGER = "manager"
ASSIGNEE = "assignee"
TENANT = "tenant"
REPORTER = "reporter"

OPEN = (Status.REPORTED, Status.ASSIGNED, Status.IN_PROGRESS)
NOT_STARTED = (Status.REPORTED, Status.ASSIGNED)
FINISHED = frozenset({Status.CONFIRMED, Status.CANCELLED})


def _stay(*statuses):
    return {status: status for status in statuses}


def _to(target, *statuses):
    return dict.fromkeys(statuses, target)


# Per action and person: the statuses it can start from, each with the status it leads to.
MOVES = {
    Kind.CHANGED: {MANAGER: _stay(*OPEN, Status.DONE)},
    Kind.ASSIGNED: {
        MANAGER: {**_stay(*OPEN), Status.REPORTED: Status.ASSIGNED},
    },
    Kind.STARTED: {
        MANAGER: _to(Status.IN_PROGRESS, *NOT_STARTED),
        ASSIGNEE: _to(Status.IN_PROGRESS, *NOT_STARTED),
    },
    Kind.DONE: {
        MANAGER: _to(Status.DONE, *OPEN),
        ASSIGNEE: _to(Status.DONE, *OPEN),
    },
    Kind.CONFIRMED: {TENANT: _to(Status.CONFIRMED, Status.DONE)},
    Kind.NOT_FIXED: {TENANT: _to(Status.IN_PROGRESS, Status.DONE)},
    Kind.CANCELLED: {
        MANAGER: _to(Status.CANCELLED, *OPEN, Status.DONE),
        TENANT: _to(Status.CANCELLED, *NOT_STARTED),
        REPORTER: _to(Status.CANCELLED, *NOT_STARTED),
    },
    Kind.NOTE: {
        person: _stay(*OPEN, Status.DONE) for person in (MANAGER, ASSIGNEE, TENANT, REPORTER)
    },
}

# Actions that need a note saying why.
NEEDS_NOTE = frozenset({Kind.NOT_FIXED, Kind.CANCELLED, Kind.NOTE})


def roles_of(repair, user, membership=None):
    """How `user` relates to `repair`. `membership` is theirs in the repair's organisation,
    if they are a member."""
    roles = set()
    if membership is not None and membership.can(Permission.MANAGE_REPAIRS):
        roles.add(MANAGER)
    if repair.assignee_id is not None and repair.assignee_id == user.pk:
        roles.add(ASSIGNEE)
    if repair.lease_id is not None and repair.lease.tenant.user_id == user.pk:
        roles.add(TENANT)
    if repair.reported_by_id == user.pk:
        roles.add(REPORTER)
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
    repair, or when the repair's status no longer allows it (for example a change made
    offline after someone else finished the repair)."""
    target = next_status(kind, status, roles)
    if target is not None:
        return target
    if not set(MOVES.get(kind, {})) & set(roles):
        raise PermissionDenied(
            _("You cannot do this on this repair."), code="repair_action_not_allowed"
        )
    raise ValidationError(
        {"kind": _("This repair has moved on since. Open it again to see where it stands.")},
        code="repair_status_changed",
    )
