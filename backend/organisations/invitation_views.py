from django.utils import timezone
from rest_framework import mixins, status, viewsets
from rest_framework.decorators import action
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response

from core.api.idempotency import IdempotentCreateMixin
from organisations import invitations
from organisations.invitation_serializers import (
    MemberInvitationSerializer,
    MyInvitationSerializer,
)
from organisations.models import MemberInvitation
from organisations.permissions import CanManageOrganisation
from organisations.scoping import OrganisationScopedMixin


class MemberInvitationViewSet(
    IdempotentCreateMixin,
    OrganisationScopedMixin,
    mixins.ListModelMixin,
    mixins.CreateModelMixin,
    mixins.DestroyModelMixin,
    viewsets.GenericViewSet,
):
    """Invitations of the active organisation not accepted or cancelled, newest first.
    Online only. DELETE cancels one."""

    queryset = (
        MemberInvitation.objects.filter(accepted_at__isnull=True, cancelled_at__isnull=True)
        .select_related("created_by")
        .prefetch_related("buildings")
        .order_by("-created_at")
    )
    serializer_class = MemberInvitationSerializer
    permission_classes = (IsAuthenticated, CanManageOrganisation)

    def get_serializer_context(self):
        context = super().get_serializer_context()
        context["now"] = timezone.now()
        if self.request is not None and self.request.user.is_authenticated:
            context["organisation"] = self.active_membership.organisation
        return context

    def perform_create(self, serializer):
        invitations.invite(self.request, self.active_membership, serializer)

    def perform_destroy(self, instance):
        invitations.cancel(self.request, self.active_membership, instance)


class MyInvitationViewSet(mixins.ListModelMixin, viewsets.GenericViewSet):
    """The open invitations for the caller's own phone number or email."""

    serializer_class = MyInvitationSerializer
    permission_classes = (IsAuthenticated,)

    def get_queryset(self):
        return (
            invitations.for_person(self.request.user)
            .select_related("organisation", "created_by")
            .order_by("-created_at")
        )

    @action(detail=True, methods=["post"])
    def accept(self, request, pk=None):
        invitations.accept(request, pk)
        return Response(status=status.HTTP_204_NO_CONTENT)

    @action(detail=True, methods=["post"])
    def decline(self, request, pk=None):
        invitations.decline(request, pk)
        return Response(status=status.HTTP_204_NO_CONTENT)
