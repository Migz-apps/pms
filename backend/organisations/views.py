from django.db.models import OuterRef, Subquery
from rest_framework import mixins, status, viewsets
from rest_framework.decorators import action
from rest_framework.exceptions import MethodNotAllowed
from rest_framework.permissions import SAFE_METHODS, BasePermission, IsAuthenticated
from rest_framework.response import Response

from core.api.idempotency import IdempotentCreateMixin
from organisations import services
from organisations.models import Membership, Organisation
from organisations.permissions import MANAGERS_ONLY, CanManageOrganisationForWrites
from organisations.roles import MANAGING_ROLES
from organisations.scoping import OrganisationScopedMixin
from organisations.serializers import (
    MembershipBuildingsSerializer,
    MembershipSerializer,
    OrganisationSerializer,
)


class CanManageThisOrganisation(BasePermission):
    message = MANAGERS_ONLY
    code = "role_not_allowed"

    def has_object_permission(self, request, view, obj):
        return request.method in SAFE_METHODS or obj.my_role in MANAGING_ROLES


class OrganisationViewSet(
    IdempotentCreateMixin,
    mixins.ListModelMixin,
    mixins.RetrieveModelMixin,
    mixins.CreateModelMixin,
    mixins.UpdateModelMixin,
    viewsets.GenericViewSet,
):
    """The organisations the caller belongs to. Creating one makes the caller its owner."""

    serializer_class = OrganisationSerializer
    permission_classes = (IsAuthenticated, CanManageThisOrganisation)
    http_method_names = ("get", "post", "patch", "head", "options")

    def get_queryset(self):
        my_role = Membership.objects.filter(organisation=OuterRef("pk"), user=self.request.user)
        return (
            Organisation.objects.filter(memberships__user=self.request.user)
            .annotate(my_role=Subquery(my_role.values("role")[:1]))
            .select_related("country")
        )

    def perform_create(self, serializer):
        services.create_organisation(self.request, serializer)

    def perform_update(self, serializer):
        actor = Membership.objects.get(organisation=serializer.instance, user=self.request.user)
        services.update_organisation(self.request, actor, serializer)


class MembershipViewSet(
    OrganisationScopedMixin,
    mixins.ListModelMixin,
    mixins.RetrieveModelMixin,
    mixins.UpdateModelMixin,
    mixins.DestroyModelMixin,
    viewsets.GenericViewSet,
):
    """Members of the active organisation (X-Organisation-ID header). People join by
    accepting an invitation (member-invitations)."""

    queryset = Membership.objects.select_related("user")
    serializer_class = MembershipSerializer
    permission_classes = (IsAuthenticated, CanManageOrganisationForWrites)
    http_method_names = ("get", "put", "patch", "delete", "head", "options")

    def update(self, request, *args, **kwargs):
        # PUT is only for the buildings below: members are changed field by field (PATCH).
        if not kwargs.get("partial"):
            raise MethodNotAllowed(request.method)
        return super().update(request, *args, **kwargs)

    @action(detail=True, methods=["put"])
    def buildings(self, request, pk=None):
        """PUT {"buildings": [ids]}: the buildings a staff member works in."""
        membership = self.get_object()
        serializer = MembershipBuildingsSerializer(
            data=request.data, context={"organisation": membership.organisation}
        )
        serializer.is_valid(raise_exception=True)
        services.set_buildings(
            request, self.active_membership, membership, serializer.validated_data["buildings"]
        )
        return Response(status=status.HTTP_204_NO_CONTENT)

    def perform_update(self, serializer):
        services.change_role(self.request, self.active_membership, serializer)

    def perform_destroy(self, instance):
        services.remove_member(self.request, self.active_membership, instance)
