from rest_framework import mixins, status, viewsets
from rest_framework.decorators import action
from rest_framework.response import Response

from core.api.idempotency import IdempotentCreateMixin
from maintenance.views import photo_response
from organisations.scoping import OrganisationScopedMixin
from tasks import photos, services
from tasks.models import Task, TaskPhoto, TaskUpdate
from tasks.serializers import (
    TaskPhotoSerializer,
    TaskPhotoUploadSerializer,
    TaskSerializer,
    TaskUpdateSerializer,
)


class TaskScopedMixin(OrganisationScopedMixin):
    """Every task of the active organisation for owners and managers; for others, the tasks
    involving them. `task_path` leads from the records to their task."""

    task_path = ""

    def get_queryset(self):
        return services.visible_to(
            super().get_queryset(), self.request.user, self.active_membership, self.task_path
        )

    def get_serializer_context(self):
        context = super().get_serializer_context()
        if self.request is not None and self.request.user.is_authenticated:
            context["organisation"] = self.active_membership.organisation
        return context

    def filtered(self, queryset, name, field):
        """The list narrowed with ?<name>=<id>."""
        value = self.request.query_params.get(name)
        if value and self.action == "list":
            return queryset.filter(**{field: value})
        return queryset


class TaskViewSet(
    IdempotentCreateMixin,
    TaskScopedMixin,
    mixins.ListModelMixin,
    mixins.RetrieveModelMixin,
    mixins.CreateModelMixin,
    mixins.UpdateModelMixin,
    viewsets.GenericViewSet,
):
    """Tasks, newest first; lists can be narrowed with ?building=<id>. Owners and managers
    give tasks and change them."""

    queryset = Task.objects.select_related("building", "unit", "assignee", "created_by").order_by(
        "-created_at"
    )
    serializer_class = TaskSerializer
    http_method_names = ("get", "post", "patch", "head", "options")

    def get_queryset(self):
        return self.filtered(super().get_queryset(), "building", "building")

    def perform_create(self, serializer):
        services.give(self.request, self.active_membership, serializer)

    def perform_update(self, serializer):
        services.edit(self.request, self.active_membership, serializer)


class TaskUpdateViewSet(
    IdempotentCreateMixin,
    TaskScopedMixin,
    mixins.ListModelMixin,
    mixins.CreateModelMixin,
    viewsets.GenericViewSet,
):
    """The history of tasks, newest first (?task=<id> for one). A new step is an action on
    the task: done, reopened or cancelled."""

    queryset = TaskUpdate.objects.select_related("by", "assignee").order_by("created_at")
    serializer_class = TaskUpdateSerializer
    task_path = "task__"

    def get_queryset(self):
        return self.filtered(super().get_queryset(), "task", "task")

    def perform_create(self, serializer):
        data = serializer.validated_data
        serializer.instance = services.act(
            self.request, data["task"], data, actor=self.active_membership
        )


class TaskPhotoUploadMixin:
    """Below IdempotentCreateMixin, which wraps this upload."""

    def create(self, request, *args, **kwargs):
        upload = TaskPhotoUploadSerializer(data=request.data, context=self.get_serializer_context())
        upload.is_valid(raise_exception=True)
        data = upload.validated_data
        photo = photos.add(request, data["task"], data["photo"], actor=self.active_membership)
        return Response(TaskPhotoSerializer(photo).data, status=status.HTTP_201_CREATED)


class TaskPhotoViewSet(
    IdempotentCreateMixin,
    TaskScopedMixin,
    TaskPhotoUploadMixin,
    mixins.ListModelMixin,
    mixins.RetrieveModelMixin,
    mixins.DestroyModelMixin,
    viewsets.GenericViewSet,
):
    """Photos of tasks (?task=<id> for one). Uploading one needs a connection; send it as
    multipart form data (task, photo), with an Idempotency-Key so a retried upload is stored
    once."""

    queryset = TaskPhoto.objects.order_by("created_at")
    serializer_class = TaskPhotoSerializer
    task_path = "task__"

    def get_queryset(self):
        return self.filtered(super().get_queryset(), "task", "task")

    def perform_destroy(self, instance):
        photos.delete(self.request, instance, actor=self.active_membership)

    @action(detail=True, methods=["get"])
    def file(self, request, pk=None):
        """The image: ?size=thumbnail for the small version."""
        return photo_response(self.get_object(), request.query_params.get("size"))
