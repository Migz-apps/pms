from django.http import FileResponse
from rest_framework import mixins, status, viewsets
from rest_framework.decorators import action
from rest_framework.response import Response

from core.api.idempotency import IdempotentCreateMixin
from maintenance import photos, services
from maintenance.models import RepairPhoto, RepairRequest, RepairUpdate
from maintenance.serializers import (
    RepairPhotoSerializer,
    RepairPhotoUploadSerializer,
    RepairRequestSerializer,
    RepairUpdateSerializer,
)
from organisations.scoping import OrganisationScopedMixin


def photo_response(photo, size):
    stored = photo.thumbnail if size == "thumbnail" else photo.image
    response = FileResponse(stored.open("rb"), content_type="image/jpeg")
    # Photos never change once stored: phones may keep them.
    response["Cache-Control"] = "private, max-age=31536000, immutable"
    return response


class RepairScopedMixin(OrganisationScopedMixin):
    """Every repair of the active organisation for owners and managers; for staff, only
    the repairs involving them. `repair_path` leads from the records to their repair."""

    repair_path = ""

    def get_queryset(self):
        return services.visible_to(
            super().get_queryset(), self.request.user, self.active_membership, self.repair_path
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


class RepairRequestViewSet(
    IdempotentCreateMixin,
    RepairScopedMixin,
    mixins.ListModelMixin,
    mixins.RetrieveModelMixin,
    mixins.CreateModelMixin,
    mixins.UpdateModelMixin,
    viewsets.GenericViewSet,
):
    """Repairs, newest first; lists can be narrowed with ?building=<id>. Any member reports a
    problem; owners and managers change its details."""

    queryset = RepairRequest.objects.select_related("reported_by", "assignee").order_by(
        "-created_at"
    )
    serializer_class = RepairRequestSerializer
    http_method_names = ("get", "post", "patch", "head", "options")

    def get_queryset(self):
        return self.filtered(super().get_queryset(), "building", "building")

    def perform_create(self, serializer):
        services.report(self.request, self.active_membership, serializer)

    def perform_update(self, serializer):
        services.edit(self.request, self.active_membership, serializer)


class RepairUpdateViewSet(
    IdempotentCreateMixin,
    RepairScopedMixin,
    mixins.ListModelMixin,
    mixins.CreateModelMixin,
    viewsets.GenericViewSet,
):
    """The history of repairs, newest first (?repair=<id> for one). A new step is an action
    on the repair: assign, start, done, cancel or a note."""

    queryset = RepairUpdate.objects.select_related("by", "assignee").order_by("created_at")
    serializer_class = RepairUpdateSerializer
    repair_path = "repair__"

    def get_queryset(self):
        return self.filtered(super().get_queryset(), "repair", "repair")

    def perform_create(self, serializer):
        data = serializer.validated_data
        serializer.instance = services.act(
            self.request, data["repair"], data, actor=self.active_membership
        )


class RepairPhotoUploadMixin:
    """Below IdempotentCreateMixin, which wraps this upload."""

    def create(self, request, *args, **kwargs):
        upload = RepairPhotoUploadSerializer(
            data=request.data, context=self.get_serializer_context()
        )
        upload.is_valid(raise_exception=True)
        data = upload.validated_data
        photo = photos.add(
            request, data["repair"], data["stage"], data["photo"], actor=self.active_membership
        )
        return Response(RepairPhotoSerializer(photo).data, status=status.HTTP_201_CREATED)


class RepairPhotoViewSet(
    IdempotentCreateMixin,
    RepairScopedMixin,
    RepairPhotoUploadMixin,
    mixins.ListModelMixin,
    mixins.RetrieveModelMixin,
    mixins.DestroyModelMixin,
    viewsets.GenericViewSet,
):
    """Photos of repairs (?repair=<id> for one). Uploading one needs a connection; send it as
    multipart form data (repair, stage, photo), with an Idempotency-Key so a retried upload
    is stored once."""

    queryset = RepairPhoto.objects.order_by("created_at")
    serializer_class = RepairPhotoSerializer
    repair_path = "repair__"

    def get_queryset(self):
        return self.filtered(super().get_queryset(), "repair", "repair")

    def perform_destroy(self, instance):
        photos.delete(self.request, instance, actor=self.active_membership)

    @action(detail=True, methods=["get"])
    def file(self, request, pk=None):
        """The image: ?size=thumbnail for the small version."""
        return photo_response(self.get_object(), request.query_params.get("size"))
