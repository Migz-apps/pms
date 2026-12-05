from django.db import transaction
from django.db.models import OuterRef, Subquery
from rest_framework import mixins, viewsets
from rest_framework.permissions import SAFE_METHODS, BasePermission, IsAuthenticated

from organisations import rules
from organisations.models import MANAGING_ROLES, Membership, Organisation, Role
from organisations.permissions import CanManageOrganisationForWrites
from organisations.scoping import OrganisationScopedMixin
from organisations.serializers import (
    MembershipCreateSerializer,
    MembershipSerializer,
    OrganisationSerializer,
)


class CanManageThisOrganisation(BasePermission):
    message = "Only owners and managers can do this."
    code = "role_not_allowed"

    def has_object_permission(self, request, view, obj):
        return request.method in SAFE_METHODS or obj.my_role in MANAGING_ROLES


class OrganisationViewSet(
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

    @transaction.atomic
    def perform_create(self, serializer):
        organisation = serializer.save()
        Membership.objects.create(
            organisation=organisation, user=self.request.user, role=Role.OWNER
        )
        organisation.my_role = Role.OWNER


class MembershipViewSet(OrganisationScopedMixin, viewsets.ModelViewSet):
    """Members of the active organisation (X-Organisation-ID header)."""

    queryset = Membership.objects.select_related("user")
    permission_classes = (IsAuthenticated, CanManageOrganisationForWrites)
    http_method_names = ("get", "post", "patch", "delete", "head", "options")

    def get_serializer_class(self):
        return MembershipCreateSerializer if self.action == "create" else MembershipSerializer

    def get_serializer_context(self):
        context = super().get_serializer_context()
        if self.request is not None and self.request.user.is_authenticated:
            context["organisation"] = self.active_membership.organisation
        return context

    def perform_create(self, serializer):
        rules.check_can_add(self.active_membership, serializer.validated_data["role"])
        super().perform_create(serializer)

    @transaction.atomic
    def perform_update(self, serializer):
        new_role = serializer.validated_data.get("role", serializer.instance.role)
        rules.check_can_change_role(self.active_membership, serializer.instance, new_role)
        serializer.save()

    @transaction.atomic
    def perform_destroy(self, instance):
        rules.check_can_remove(self.active_membership, instance)
        instance.delete()
