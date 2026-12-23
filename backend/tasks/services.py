"""Giving tasks and acting on them, shared by the API and offline sync, so both apply the
same rules, audit log and change events. Each runs in one transaction."""

from django.db import transaction
from django.db.models import Q
from django.utils.translation import gettext_lazy as _
from rest_framework.exceptions import PermissionDenied, ValidationError

from audit.services import changes_between
from organisations.permissions import MANAGERS_ONLY
from organisations.roles import Permission
from organisations.services import managers_of
from sync.events import record_change
from sync.models import ChangeEvent
from tasks import audit, workflow
from tasks.models import Task, TaskPhoto, TaskUpdate

Kind = TaskUpdate.Kind

# Sync entity names, as phones know them.
ENTITIES = {Task: "tasks", TaskUpdate: "task_updates", TaskPhoto: "task_photos"}


def involving(user, path=""):
    """Tasks given to `user` now or before, or that they acted on. `path` leads from the
    queried records to their task, for example "task__"."""
    touched = TaskUpdate.objects.filter(Q(by=user) | Q(assignee=user)).values("task_id")
    return Q(**{f"{path}assignee": user}) | Q(**{f"{path}id__in": touched})


def visible_to(queryset, user, membership, path=""):
    """Every task for owners and managers; for others, the tasks involving them."""
    if membership.can(Permission.MANAGE_TASKS):
        return queryset
    return queryset.filter(involving(user, path))


def require_manager(actor):
    if not actor.can(Permission.MANAGE_TASKS):
        raise PermissionDenied(MANAGERS_ONLY, code="role_not_allowed")


def locked(task):
    """The task, locked until the transaction ends, so two actions at once cannot both start
    from the same status."""
    return Task.objects.select_for_update(of=("self",)).get(pk=task.pk)


@transaction.atomic
def give(request, actor, serializer):
    """A new task, by an owner or manager."""
    require_manager(actor)
    task = serializer.save(organisation=actor.organisation, created_by=request.user)
    update = TaskUpdate.objects.create(
        organisation_id=task.organisation_id,
        task=task,
        kind=Kind.CREATED,
        assignee=task.assignee,
        by=request.user,
    )
    audit.action(request, update)
    notify(request, update)
    return task


@transaction.atomic
def edit(request, actor, serializer):
    """Changes the details, the person or the due date: owners and managers, while open."""
    task = locked(serializer.instance)
    workflow.check(Kind.CHANGED, task.status, workflow.roles_of(task, request.user, actor))
    before = audit.snapshot(task)
    serializer.instance = task
    task = serializer.save()
    changes = changes_between(before, audit.snapshot(task))
    if changes:
        update = TaskUpdate.objects.create(
            organisation_id=task.organisation_id,
            task=task,
            kind=Kind.CHANGED,
            changes=changes,
            assignee=task.assignee if "assignee" in changes else None,
            by=request.user,
        )
        audit.action(request, update)
        notify(request, update)
    return task


def already_applied(organisation_id, client_id):
    if client_id is None:
        return None
    return TaskUpdate.objects.filter(organisation_id=organisation_id, client_id=client_id).first()


@transaction.atomic
def act(request, task, data, *, actor=None, client_id=None):
    """Done, reopened or cancelled by the caller (`data`: kind and note). Done needs a photo
    of the work when the task asks for one. Returns the new step of its history."""
    existing = already_applied(task.organisation_id, client_id)
    if existing is not None:
        return existing
    task = locked(task)
    kind = data["kind"]
    task.status = workflow.check(kind, task.status, workflow.roles_of(task, request.user, actor))
    if kind == Kind.DONE and task.photo_needed and not task.photos.exists():
        raise ValidationError({"kind": _("Add a photo of the work first.")}, code="photo_needed")
    task.save()
    update = TaskUpdate.objects.create(
        organisation_id=task.organisation_id,
        task=task,
        kind=kind,
        note=data.get("note", ""),
        by=request.user,
        client_id=client_id,
    )
    audit.action(request, update)
    notify(request, update)
    return update


def involved(task):
    """Everyone a task concerns: the owners and managers, who gave it, and everyone it was
    ever given to."""
    people = {*managers_of(task.organisation_id), task.created_by_id, task.assignee_id}
    people.update(
        TaskUpdate.objects.filter(task=task, assignee__isnull=False).values_list(
            "assignee_id", flat=True
        )
    )
    return [pk for pk in people if pk is not None]


def notify(request, record, kind=ChangeEvent.Kind.CREATED):
    """A change event for a step of a task's history or a photo, for everyone involved."""
    record_change(
        request,
        ENTITIES[type(record)],
        record.pk,
        kind,
        organisation_id=record.organisation_id,
        fields=["kind"] if isinstance(record, TaskUpdate) else ["task"],
        recipient_ids=involved(record.task),
        record=record,
    )
