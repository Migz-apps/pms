from django.db.models import OuterRef, Subquery
from rest_framework import mixins, viewsets
from rest_framework.permissions import SAFE_METHODS, BasePermission, IsAuthenticated

from core.api.idempotency import IdempotentCreateMixin
from organisations import services
from organisations.models import Membership, Organisation
from organisations.permissions import MANAGERS_ONLY, CanManageOrganisationForWrites
from organisations.roles import MANAGING_ROLES
from organisations.scoping import OrganisationScopedMixin
from organisations.serializers import (
    MembershipCreateSerializer,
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


class MembershipViewSet(IdempotentCreateMixin, OrganisationScopedMixin, viewsets.ModelViewSet):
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
        services.add_member(self.request, self.active_membership, serializer)

    def perform_update(self, serializer):
        services.change_role(self.request, self.active_membership, serializer)

    def perform_destroy(self, instance):
        services.remove_member(self.request, self.active_membership, instance)
