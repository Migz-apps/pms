"""Getting access: landlord requests, tenant requests and the caller's roles."""

from django.db import transaction
from rest_framework import mixins, status, viewsets
from rest_framework.decorators import action
from rest_framework.permissions import BasePermission, IsAuthenticated
from rest_framework.response import Response
from rest_framework.views import APIView

from organisations import landlords, tenants
from organisations.access_serializers import (
    FindLandlordSerializer,
    IncomingTenantRequestSerializer,
    LandlordApplicationSerializer,
    OrganisationSummarySerializer,
    TenantRequestSerializer,
)
from organisations.models import LandlordApplication, Membership, TenantRequest
from organisations.permissions import MANAGERS_ONLY
from organisations.roles import MANAGING_ROLES, Permission, Role
from organisations.scoping import OrganisationScopedMixin
from tenancies import linking
from tenancies.models import Tenant
from tenancies.tenant_serializers import AcceptSerializer

# The portal each membership role opens in the app.
PORTAL_OF_ROLE = {Role.OWNER: "landlord", Role.MANAGER: "landlord", Role.STAFF: "staff"}


class LandlordApplicationViewSet(
    mixins.ListModelMixin, mixins.CreateModelMixin, viewsets.GenericViewSet
):
    """The caller's requests for landlord access, newest first."""

    serializer_class = LandlordApplicationSerializer

    def get_queryset(self):
        return LandlordApplication.objects.filter(user=self.request.user).select_related(
            "organisation"
        )

    def perform_create(self, serializer):
        landlords.apply(self.request, serializer)


class FindLandlordView(APIView):
    """POST {identifier}: the landlord's organisations, to confirm before asking to join.
    POST keeps the phone number or email out of web addresses and server logs."""

    def post(self, request):
        serializer = FindLandlordSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        organisations = tenants.landlord_organisations(
            serializer.validated_data["identifier"], request.user
        )
        return Response(OrganisationSummarySerializer(organisations, many=True).data)


class MyTenantRequestViewSet(
    mixins.ListModelMixin, mixins.CreateModelMixin, viewsets.GenericViewSet
):
    """Requests the caller sent to landlords."""

    serializer_class = TenantRequestSerializer

    def get_queryset(self):
        return TenantRequest.objects.filter(user=self.request.user).select_related("organisation")

    def perform_create(self, serializer):
        data = serializer.validated_data
        serializer.instance = tenants.send(
            self.request, data["organisation"], data.get("message", "")
        )

    @action(detail=True, methods=["post"])
    def withdraw(self, request, pk=None):
        tenant_request = tenants.withdraw(request, self.get_object())
        return Response(self.get_serializer(tenant_request).data)


class CanDecideTenantRequests(BasePermission):
    message = MANAGERS_ONLY
    code = "role_not_allowed"

    def has_permission(self, request, view):
        return view.active_membership.can(Permission.DECIDE_TENANT_REQUESTS)


class TenantRequestViewSet(OrganisationScopedMixin, mixins.ListModelMixin, viewsets.GenericViewSet):
    """Requests to join the active organisation (X-Organisation-ID header) as a tenant.
    Filter with ?status=pending."""

    queryset = TenantRequest.objects.select_related("user")
    serializer_class = IncomingTenantRequestSerializer
    permission_classes = (IsAuthenticated, CanDecideTenantRequests)

    def get_queryset(self):
        queryset = super().get_queryset()
        wanted = self.request.query_params.get("status")
        return queryset.filter(status=wanted) if wanted else queryset

    @action(detail=True, methods=["post"])
    def accept(self, request, pk=None):
        """Optional body {tenant}: the landlord's tenant record to link the person to; without
        it, a new record is made from their details."""
        choice = AcceptSerializer(data=request.data)
        choice.is_valid(raise_exception=True)
        with transaction.atomic():
            response = self._decide(request, accept=True)
            linking.link_accepted_request(
                request,
                self.active_membership,
                self.get_object(),
                choice.validated_data.get("tenant"),
            )
        return response

    @action(detail=True, methods=["post"])
    def decline(self, request, pk=None):
        return self._decide(request, accept=False)

    def _decide(self, request, accept):
        tenant_request = tenants.decide(
            request, self.active_membership, self.get_object(), accept=accept
        )
        return Response(self.get_serializer(tenant_request).data)


class MyRolesView(APIView):
    """Everything the caller can open in the app: each organisation they run or work in,
    each landlord they rent from, and their latest landlord request."""

    def get(self, request):
        memberships = Membership.objects.filter(
            user=request.user, organisation__closed_at__isnull=True
        ).select_related("organisation")
        # A tenant role comes from the landlord's tenant record linked to this account.
        rentals = Tenant.objects.filter(
            user=request.user,
            archived_at__isnull=True,
            organisation__closed_at__isnull=True,
        ).select_related("organisation")
        roles = [
            self._role(PORTAL_OF_ROLE[m.role], m.organisation, m.role) for m in memberships
        ] + [self._role("tenant", t.organisation, "tenant") for t in rentals]
        application = (
            LandlordApplication.objects.filter(user=request.user).order_by("-created_at").first()
        )
        return Response(
            {
                "roles": roles,
                "landlord_application": (
                    LandlordApplicationSerializer(application).data if application else None
                ),
                "is_landlord": any(m.role in MANAGING_ROLES for m in memberships),
            },
            status=status.HTTP_200_OK,
        )

    @staticmethod
    def _role(portal, organisation, role):
        return {
            "portal": portal,
            "role": role,
            "organisation": OrganisationSummarySerializer(organisation).data,
        }
