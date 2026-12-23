from django.http import FileResponse
from rest_framework import mixins, status, viewsets
from rest_framework.decorators import action
from rest_framework.exceptions import PermissionDenied
from rest_framework.permissions import SAFE_METHODS, BasePermission, IsAuthenticated
from rest_framework.response import Response

from core.api.idempotency import IdempotentCreateMixin
from notifications.reach import reach_of
from organisations.models import BuildingAssignment
from organisations.permissions import MANAGERS_ONLY
from organisations.roles import Permission, Role
from organisations.scoping import OrganisationScopedMixin, get_active_membership
from properties.models import Unit
from tenancies import deposits, documents, invitations, services
from tenancies.deposit_serializers import DepositEntrySerializer
from tenancies.models import DepositEntry, Lease, LeaseDocument, Tenant, TenantInvitation
from tenancies.rules import with_current_unit
from tenancies.serializers import (
    LeaseSerializer,
    StaffTenantSerializer,
    TenantSerializer,
)
from tenancies.tenant_serializers import (
    DocumentUploadSerializer,
    InvitationSerializer,
    LeaseDocumentSerializer,
)


def document_response(document):
    """The file, for the people allowed to see it only; never cached by shared caches."""
    content_type = "application/pdf" if document.kind == LeaseDocument.Kind.PDF else "image/jpeg"
    response = FileResponse(document.file.open("rb"), content_type=content_type)
    response["Content-Disposition"] = "attachment"
    response["X-Content-Type-Options"] = "nosniff"
    response["Cache-Control"] = "private, max-age=31536000, immutable"
    return response


class CanManageTenantsForWrites(BasePermission):
    """Every member can see tenants (staff in part); only owners and managers change them."""

    message = MANAGERS_ONLY
    code = "role_not_allowed"

    def has_permission(self, request, view):
        if request.method in SAFE_METHODS:
            return True
        return get_active_membership(request).can(Permission.MANAGE_TENANTS)


class CanSeeLeases(CanManageTenantsForWrites):
    """Leases and deposits are money and contracts: owners and managers only."""

    def has_permission(self, request, view):
        if not get_active_membership(request).can(Permission.VIEW_LEASES):
            return False
        return super().has_permission(request, view)


class TenancyRecordViewSet(IdempotentCreateMixin, OrganisationScopedMixin, viewsets.GenericViewSet):
    """Records of the active organisation (X-Organisation-ID header), changed through the
    services so the API and offline sync apply the same rules."""

    # Narrows lists, e.g. ?unit=<id>, for the fields named here.
    list_filters = ()

    def get_queryset(self):
        queryset = super().get_queryset()
        if self.action == "list":
            for name in self.list_filters:
                value = self.request.query_params.get(name)
                if value:
                    queryset = queryset.filter(**{name: value})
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


class TenantViewSet(TenancyRecordViewSet, viewsets.ModelViewSet):
    queryset = Tenant.objects.order_by("full_name")
    permission_classes = (IsAuthenticated, CanManageTenantsForWrites)
    http_method_names = ("get", "post", "patch", "delete", "head", "options")

    def get_queryset(self):
        tenants = with_current_unit(super().get_queryset())
        membership = self.active_membership
        if membership.role != Role.STAFF:
            return tenants
        # Staff: the tenants living in the buildings they work in.
        mine = BuildingAssignment.objects.filter(membership=membership).values("building_id")
        return tenants.filter(current_unit_id__in=Unit.objects.filter(building__in=mine))

    def get_serializer_class(self):
        if self.active_membership.can(Permission.VIEW_LEASES):
            return TenantSerializer
        return StaffTenantSerializer

    @action(detail=True, methods=["get"])
    def reach(self, request, pk=None):
        """Whether the tenant gets notifications: {"reach": "on" | "off" | "no_account"}.
        Owners and managers only."""
        if not self.active_membership.can(Permission.VIEW_LEASES):
            raise PermissionDenied(MANAGERS_ONLY, code="role_not_allowed")
        return Response({"reach": reach_of(self.get_object())})


class LeaseViewSet(TenancyRecordViewSet, viewsets.ModelViewSet):
    queryset = Lease.objects.order_by("-start_date")
    serializer_class = LeaseSerializer
    permission_classes = (IsAuthenticated, CanSeeLeases)
    http_method_names = ("get", "post", "patch", "delete", "head", "options")
    list_filters = ("unit", "tenant")


class DepositEntryViewSet(
    TenancyRecordViewSet, mixins.ListModelMixin, mixins.CreateModelMixin, mixins.RetrieveModelMixin
):
    """Deposit money of the active organisation's leases. Entries are never changed or
    removed: a mistake is undone by a reversal, itself a new entry."""

    queryset = DepositEntry.objects.select_related("lease")
    serializer_class = DepositEntrySerializer
    permission_classes = (IsAuthenticated, CanSeeLeases)
    list_filters = ("lease",)

    def perform_create(self, serializer):
        deposits.record(self.request, self.active_membership, serializer)


class DocumentUploadMixin:
    """Below IdempotentCreateMixin, which wraps this upload."""

    def create(self, request, *args, **kwargs):
        upload = DocumentUploadSerializer(data=request.data, context=self.get_serializer_context())
        upload.is_valid(raise_exception=True)
        document = documents.add(
            request,
            self.active_membership,
            upload.validated_data["lease"],
            upload.validated_data["file"],
        )
        return Response(LeaseDocumentSerializer(document).data, status=status.HTTP_201_CREATED)


class LeaseDocumentViewSet(
    TenancyRecordViewSet,
    DocumentUploadMixin,
    mixins.ListModelMixin,
    mixins.RetrieveModelMixin,
    mixins.DestroyModelMixin,
):
    """Documents of the active organisation's leases. Adding one is optional and needs a
    connection; send it as multipart form data (lease, file), with an Idempotency-Key so
    a retried upload is stored once."""

    queryset = LeaseDocument.objects.all()
    serializer_class = LeaseDocumentSerializer
    permission_classes = (IsAuthenticated, CanSeeLeases)
    list_filters = ("lease",)

    @action(detail=True, methods=["get"])
    def file(self, request, pk=None):
        return document_response(self.get_object())


class TenantInvitationViewSet(
    OrganisationScopedMixin,
    mixins.CreateModelMixin,
    mixins.DestroyModelMixin,
    viewsets.GenericViewSet,
):
    """POST {tenant}: a new invitation code for that tenant, shown once (any earlier code
    stops working). DELETE: cancels a code that was not used yet."""

    queryset = TenantInvitation.objects.all()
    serializer_class = InvitationSerializer
    permission_classes = (IsAuthenticated, CanManageTenantsForWrites)

    def get_serializer_context(self):
        context = super().get_serializer_context()
        if self.request is not None and self.request.user.is_authenticated:
            context["organisation"] = self.active_membership.organisation
        return context

    def create(self, request, *args, **kwargs):
        serializer = self.get_serializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        invitation, code = invitations.create(
            request, self.active_membership, serializer.validated_data["tenant"]
        )
        return Response(
            {"id": str(invitation.pk), "code": code, "expires_at": invitation.expires_at},
            status=status.HTTP_201_CREATED,
        )

    def perform_destroy(self, instance):
        invitations.cancel(self.request, self.active_membership, instance)
