from rest_framework import mixins, viewsets
from rest_framework.decorators import action
from rest_framework.permissions import BasePermission, IsAuthenticated
from rest_framework.response import Response

from core.api.idempotency import IdempotentCreateMixin
from notifications import announcements
from notifications.models import Announcement
from notifications.serializers import AnnouncementSerializer
from organisations.permissions import MANAGERS_ONLY
from organisations.roles import Permission
from organisations.scoping import OrganisationScopedMixin, get_active_membership


class CanSendAnnouncements(BasePermission):
    message = MANAGERS_ONLY
    code = "role_not_allowed"

    def has_permission(self, request, view):
        return get_active_membership(request).can(Permission.SEND_ANNOUNCEMENTS)


class AnnouncementViewSet(
    IdempotentCreateMixin,
    OrganisationScopedMixin,
    mixins.ListModelMixin,
    mixins.CreateModelMixin,
    viewsets.GenericViewSet,
):
    """The announcements the active organisation sent, newest first; POST sends one (with
    an Idempotency-Key). GET announcements/recipients?building=<id>: how many people it
    would reach (no building: every building)."""

    queryset = Announcement.objects.select_related("building")
    serializer_class = AnnouncementSerializer
    permission_classes = (IsAuthenticated, CanSendAnnouncements)

    def get_serializer_context(self):
        return {**super().get_serializer_context(), "organisation": self.organisation}

    @property
    def organisation(self):
        return self.active_membership.organisation

    def perform_create(self, serializer):
        announcements.send(self.request, self.active_membership, serializer)

    @action(detail=False, methods=["get"])
    def recipients(self, request):
        building_id = request.query_params.get("building")
        building = None
        if building_id:
            serializer = self.get_serializer(data={"building": building_id}, partial=True)
            serializer.is_valid(raise_exception=True)
            building = serializer.validated_data["building"]
        count = len(announcements.recipients(self.organisation, building))
        return Response({"count": count})
