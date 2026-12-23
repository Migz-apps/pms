from django.http import FileResponse
from django.utils.translation import get_language
from rest_framework import mixins, serializers, status, viewsets
from rest_framework.decorators import action
from rest_framework.permissions import SAFE_METHODS, BasePermission, IsAuthenticated
from rest_framework.response import Response
from rest_framework.views import APIView

from core.api.idempotency import IdempotentCreateMixin
from organisations.buildings import for_member
from organisations.permissions import MANAGERS_ONLY
from organisations.roles import Permission
from organisations.scoping import OrganisationScopedMixin, get_active_membership
from properties import address_lookup, services
from properties.models import Building, Floor, PropertyPhoto, Unit
from properties.serializers import (
    BuildingSerializer,
    FloorSerializer,
    PhotoUploadSerializer,
    PropertyPhotoSerializer,
    UnitSerializer,
)


class CanManagePropertiesForWrites(BasePermission):
    """Every member can see properties; only owners and managers can change them."""

    message = MANAGERS_ONLY
    code = "role_not_allowed"

    def has_permission(self, request, view):
        if request.method in SAFE_METHODS:
            return True
        return get_active_membership(request).can(Permission.MANAGE_PROPERTIES)


class PropertyRecordViewSet(IdempotentCreateMixin, OrganisationScopedMixin, viewsets.ModelViewSet):
    """Buildings, floors and units of the active organisation (X-Organisation-ID header).
    Lists can be narrowed with ?building=<id>."""

    permission_classes = (IsAuthenticated, CanManagePropertiesForWrites)
    http_method_names = ("get", "post", "patch", "delete", "head", "options")
    # The field that links a record to its building, for ?building=<id>.
    building_filter = None
    # How the records lead to their building; staff see only their own buildings.
    building_paths = ()

    def get_queryset(self):
        queryset = for_member(super().get_queryset(), self.active_membership, *self.building_paths)
        building = self.request.query_params.get("building")
        if building and self.building_filter and self.action == "list":
            queryset = queryset.filter(**{self.building_filter: building})
        return queryset

    def get_serializer_context(self):
        context = super().get_serializer_context()
        if self.request is not None and self.request.user.is_authenticated:
            context["organisation"] = self.active_membership.organisation
        return context

    def perform_create(self, serializer):
        services.create(self.request, self.active_membership, serializer)

    def perform_update(self, serializer):
        services.update(self.request, self.active_membership, serializer)

    def perform_destroy(self, instance):
        services.delete(self.request, self.active_membership, instance)


class BuildingViewSet(PropertyRecordViewSet):
    queryset = Building.objects.order_by("name")
    serializer_class = BuildingSerializer
    building_paths = ("pk",)


class FloorViewSet(PropertyRecordViewSet):
    queryset = Floor.objects.order_by("building", "level")
    serializer_class = FloorSerializer
    building_paths = ("building",)
    building_filter = "building"


class UnitViewSet(PropertyRecordViewSet):
    queryset = Unit.objects.order_by("building", "name")
    serializer_class = UnitSerializer
    building_paths = ("building",)
    building_filter = "building"


class PhotoUploadMixin:
    """Below IdempotentCreateMixin, which wraps this upload."""

    def create(self, request, *args, **kwargs):
        upload = PhotoUploadSerializer(
            data=request.data,
            context={"request": request, "organisation": self.active_membership.organisation},
        )
        upload.is_valid(raise_exception=True)
        photo = services.add_photo(
            request,
            self.active_membership,
            upload.validated_data["target"],
            upload.validated_data["photo"],
        )
        return Response(PropertyPhotoSerializer(photo).data, status=status.HTTP_201_CREATED)


class PropertyPhotoViewSet(
    IdempotentCreateMixin,
    OrganisationScopedMixin,
    PhotoUploadMixin,
    mixins.ListModelMixin,
    mixins.RetrieveModelMixin,
    mixins.DestroyModelMixin,
    viewsets.GenericViewSet,
):
    """Photos of the active organisation's buildings and units. Uploading one is optional
    and needs a connection; send it as multipart form data (building or unit, photo), with
    an Idempotency-Key so a retried upload is stored once."""

    queryset = PropertyPhoto.objects.all()
    serializer_class = PropertyPhotoSerializer
    permission_classes = (IsAuthenticated, CanManagePropertiesForWrites)

    def get_queryset(self):
        return for_member(
            super().get_queryset(), self.active_membership, "building", "unit__building"
        )

    def perform_destroy(self, instance):
        services.delete(self.request, self.active_membership, instance)

    @action(detail=True, methods=["get"])
    def file(self, request, pk=None):
        """The image: ?size=thumbnail for the small version."""
        photo = self.get_object()
        stored = photo.thumbnail if request.query_params.get("size") == "thumbnail" else photo.image
        response = FileResponse(stored.open("rb"), content_type="image/jpeg")
        # Photos never change once stored: phones may keep them.
        response["Cache-Control"] = "private, max-age=31536000, immutable"
        return response


class AddressLookupView(APIView):
    """GET ?q=<address or building name>: matching places in the active organisation's
    country, for the "Find" button. Owners and managers only."""

    class Query(serializers.Serializer):
        q = serializers.CharField(min_length=3, max_length=200)

    def get(self, request):
        membership = get_active_membership(request)
        if not membership.can(Permission.MANAGE_PROPERTIES):
            self.permission_denied(request, message=MANAGERS_ONLY, code="role_not_allowed")
        query = self.Query(data=request.query_params)
        query.is_valid(raise_exception=True)
        results = address_lookup.find(
            request.user,
            query.validated_data["q"],
            membership.organisation.country_id,
            get_language() or "en",
        )
        return Response({"results": results})
