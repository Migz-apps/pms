"""Errors and crashes, grouped (monitoring.errors): open ones first, newest last seen first;
each group with its latest occurrences, resolved or reopened by the team."""

from django.shortcuts import get_object_or_404
from django.utils import timezone
from rest_framework import serializers
from rest_framework.response import Response

from audit import actions
from audit.services import record
from console.permissions import ConsoleListView, ConsoleView
from console.roles import PlatformPermission
from core.api.pagination import NewestFirstCursorPagination
from monitoring.models import ErrorGroup, Source

LATEST_OCCURRENCES = 20


class LastSeenPagination(NewestFirstCursorPagination):
    ordering = "-last_seen_at"


def group_data(group):
    return {
        "id": str(group.pk),
        "source": group.source,
        "kind": group.kind,
        "title": group.title,
        "location": group.location,
        "first_seen_at": group.first_seen_at,
        "last_seen_at": group.last_seen_at,
        "occurrences": group.occurrences,
        "status": group.status,
        "resolved_at": group.resolved_at,
        "resolved_by": group.resolved_by.full_name if group.resolved_by else None,
        "came_back_at": group.came_back_at,
    }


class FiltersSerializer(serializers.Serializer):
    status = serializers.ChoiceField(
        choices=ErrorGroup.Status.choices, default=ErrorGroup.Status.OPEN
    )
    source = serializers.ChoiceField(choices=Source.choices, required=False)


class ErrorsView(ConsoleListView):
    """GET ?status=open|resolved (default open)&source=server|android|ios|web."""

    pagination_class = LastSeenPagination

    def get(self, request):
        filters = FiltersSerializer(data=request.query_params)
        filters.is_valid(raise_exception=True)
        groups = ErrorGroup.objects.filter(status=filters.validated_data["status"])
        if "source" in filters.validated_data:
            groups = groups.filter(source=filters.validated_data["source"])
        return self.page_of(groups.select_related("resolved_by"), group_data)


class ErrorView(ConsoleView):
    """GET: one error group with its latest occurrences."""

    def get(self, request, pk):
        group = get_object_or_404(ErrorGroup.objects.select_related("resolved_by"), pk=pk)
        events = group.events.order_by("-occurred_at")[:LATEST_OCCURRENCES]
        return Response(
            {
                **group_data(group),
                "occurrences_shown": [
                    {
                        "occurred_at": event.occurred_at,
                        "message": event.message,
                        "stack": event.stack,
                        "request_id": event.request_id,
                        "endpoint": event.endpoint,
                        "app_version": event.app_version,
                        "app_build": event.app_build,
                        "user_id": str(event.user_id) if event.user_id else None,
                    }
                    for event in events
                ],
            }
        )


class StatusChangeView(ConsoleView):
    platform_permission = PlatformPermission.RESOLVE_ERRORS
    new_status = None
    action = None

    def post(self, request, pk):
        group = get_object_or_404(ErrorGroup.objects.select_related("resolved_by"), pk=pk)
        before = group.status
        group.status = self.new_status
        if self.new_status == ErrorGroup.Status.RESOLVED:
            group.resolved_at = timezone.now()
            group.resolved_by = request.user
        group.save(update_fields=("status", "resolved_at", "resolved_by", "updated_at"))
        changes = {"status": [before, group.status]}
        record(self.action, target=group, request=request, changes=changes)
        return Response(group_data(group))


class ResolveView(StatusChangeView):
    """POST: marks the error resolved; it opens again if it happens after now."""

    new_status = ErrorGroup.Status.RESOLVED
    action = actions.ERROR_RESOLVED


class ReopenView(StatusChangeView):
    """POST: opens a resolved error again."""

    new_status = ErrorGroup.Status.OPEN
    action = actions.ERROR_REOPENED
