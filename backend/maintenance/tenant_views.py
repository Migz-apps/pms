"""The tenant's side of repairs: reporting a problem in their unit, following it, then
confirming and rating the work. Online only, like the rest of the tenant side, and scoped
to the caller's own leases (see tenancies.tenant_views)."""

from django.db.models import Prefetch
from rest_framework import mixins, status, viewsets
from rest_framework.decorators import action
from rest_framework.response import Response

from billing.tenant_serializers import OrganisationQuerySerializer
from core.api.idempotency import IdempotentCreateMixin
from maintenance import photos, services
from maintenance.models import RepairPhoto, RepairRequest, RepairUpdate
from maintenance.tenant_serializers import (
    TenantActionSerializer,
    TenantPhotoSerializer,
    TenantPhotoUploadSerializer,
    TenantRepairCreateSerializer,
    TenantRepairSerializer,
)
from maintenance.views import photo_response
from tenancies.tenant_views import TenantScopedMixin


class MyRepairViewSet(
    IdempotentCreateMixin,
    TenantScopedMixin,
    mixins.ListModelMixin,
    mixins.RetrieveModelMixin,
    mixins.CreateModelMixin,
    viewsets.GenericViewSet,
):
    """The repairs of the caller's leases, newest first: GET ?organisation=<id> lists those
    at one landlord. POST reports a problem in the unit of a running lease."""

    queryset = RepairRequest.objects.select_related(
        "building", "unit", "assignee"
    ).prefetch_related(
        Prefetch("updates", RepairUpdate.objects.select_related("by", "assignee")),
        "photos",
    )
    tenant_path = "lease__tenant"

    def get_serializer_class(self):
        return TenantRepairCreateSerializer if self.action == "create" else TenantRepairSerializer

    def get_queryset(self):
        queryset = super().get_queryset()
        if self.action == "list":
            query = OrganisationQuerySerializer(data=self.request.query_params)
            query.is_valid(raise_exception=True)
            queryset = queryset.filter(organisation_id=query.validated_data["organisation"])
        return queryset

    def perform_create(self, serializer):
        serializer.instance = services.report_for_tenant(self.request, serializer)


class MyRepairUpdateViewSet(
    IdempotentCreateMixin, TenantScopedMixin, mixins.CreateModelMixin, viewsets.GenericViewSet
):
    """POST {repair, kind, note, rating}: confirm (with an optional rating), say it is not
    fixed, cancel before work starts, or add a note. Answers with the repair."""

    queryset = RepairUpdate.objects.all()
    serializer_class = TenantActionSerializer
    tenant_path = "repair__lease__tenant"

    def perform_create(self, serializer):
        data = serializer.validated_data
        serializer.instance = services.act(self.request, data["repair"], data)


class MyRepairPhotoUploadMixin:
    """Below IdempotentCreateMixin, which wraps this upload."""

    def create(self, request, *args, **kwargs):
        upload = TenantPhotoUploadSerializer(data=request.data, context={"request": request})
        upload.is_valid(raise_exception=True)
        data = upload.validated_data
        photo = photos.add(request, data["repair"], RepairPhoto.Stage.REPORTED, data["photo"])
        return Response(
            TenantPhotoSerializer(photo, context={"request": request}).data,
            status=status.HTTP_201_CREATED,
        )


class MyRepairPhotoViewSet(
    IdempotentCreateMixin,
    TenantScopedMixin,
    MyRepairPhotoUploadMixin,
    mixins.DestroyModelMixin,
    viewsets.GenericViewSet,
):
    """Photos of the caller's repairs. Uploading one (multipart form data: repair, photo)
    needs a connection; send it with an Idempotency-Key so a retry is stored once."""

    queryset = RepairPhoto.objects.select_related("repair")
    tenant_path = "repair__lease__tenant"

    def perform_destroy(self, instance):
        photos.delete(self.request, instance)

    @action(detail=True, methods=["get"])
    def file(self, request, pk=None):
        """The image: ?size=thumbnail for the small version."""
        return photo_response(self.get_object(), request.query_params.get("size"))
