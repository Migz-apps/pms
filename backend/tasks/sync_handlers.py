"""Tasks on phones: every task for owners and managers, and for others the tasks given to
them now or before, or that they acted on. Tasks are given, changed and acted on offline; an
action keeps the phone's ID so one sent again is never applied twice. Photos are uploaded
online only. Registered in sync.handlers."""

from django.db.models import Q

from organisations.models import Membership
from organisations.roles import Permission, roles_with
from organisations.scoping import find_membership
from sync.handler_base import Handler, organisation_id_from
from tasks import services
from tasks.models import Task, TaskPhoto, TaskUpdate
from tasks.serializers import TaskPhotoSerializer, TaskSerializer, TaskUpdateSerializer

DETAILS = frozenset({"title", "details", "assignee", "due_on", "photo_needed"})


class TaskRecordsHandler(Handler):
    model = None
    # How the records lead to their task, for people other than owners and managers.
    task_path = ""
    # The related records whose names come with each record.
    related = ()

    def queryset(self, user, organisation_ids):
        managing = Membership.objects.filter(
            user=user,
            organisation_id__in=organisation_ids,
            role__in=roles_with(Permission.MANAGE_TASKS),
        ).values("organisation_id")
        return (
            self.model.objects.filter(organisation_id__in=organisation_ids)
            .filter(Q(organisation_id__in=managing) | services.involving(user, self.task_path))
            .select_related(*self.related)
        )

    def _serializer(self, request, organisation, **kwargs):
        return self.serializer_class(
            context={"request": request, "organisation": organisation}, **kwargs
        )


class TaskHandler(TaskRecordsHandler):
    entity = "tasks"
    model = Task
    serializer_class = TaskSerializer
    creatable = DETAILS | {"building", "unit"}
    editable = DETAILS
    references = frozenset({"building", "unit"})
    related = ("building", "unit", "assignee", "created_by")

    def create(self, request, values, organisation_id):
        actor = find_membership(request.user, organisation_id_from(organisation_id))
        serializer = self._serializer(request, actor.organisation, data=values)
        serializer.is_valid(raise_exception=True)
        return services.give(request, actor, serializer)

    def update(self, request, instance, values):
        actor = find_membership(request.user, instance.organisation_id)
        serializer = self._serializer(
            request, actor.organisation, instance=instance, data=values, partial=True
        )
        serializer.is_valid(raise_exception=True)
        return services.edit(request, actor, serializer)


class TaskUpdateHandler(TaskRecordsHandler):
    """Each new one is an action on a task, checked against where the task stands on the
    server: an action made offline after the task moved on is refused."""

    entity = "task_updates"
    model = TaskUpdate
    serializer_class = TaskUpdateSerializer
    task_path = "task__"
    creatable = frozenset({"task", "kind", "note"})
    references = frozenset({"task"})
    keeps_client_id = True
    related = ("by", "assignee")

    def create(self, request, values, organisation_id):
        client_id = values.pop("client_id", None)
        actor = find_membership(request.user, organisation_id_from(organisation_id))
        existing = services.already_applied(actor.organisation_id, client_id)
        if existing is not None:
            # Sent again, even long after: the action already applied, never a second time.
            return existing
        serializer = self._serializer(request, actor.organisation, data=values)
        serializer.is_valid(raise_exception=True)
        data = serializer.validated_data
        return services.act(request, data["task"], data, actor=actor, client_id=client_id)


class TaskPhotoHandler(TaskRecordsHandler):
    """Read only: photos are uploaded and removed online."""

    entity = "task_photos"
    model = TaskPhoto
    serializer_class = TaskPhotoSerializer
    task_path = "task__"
