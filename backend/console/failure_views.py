"""Failures: scheduled jobs that failed or are late, the last backup, notifications that could
not be delivered, offline changes the server refused, and the server's health."""

from datetime import timedelta

from django.db.models import Count
from django.shortcuts import get_object_or_404
from django.utils import timezone
from rest_framework.response import Response

from audit import actions
from audit.services import record
from console.permissions import ConsoleListView, ConsoleView
from console.roles import PlatformPermission
from monitoring import health
from monitoring.jobs import JOBS, is_late
from monitoring.models import BackupRun, JobState
from notifications.models import NotificationDelivery
from sync.models import RefusedChange

DELIVERY_DAYS = 7
REFUSED_DAYS = 30
LATEST_FAILED_DELIVERIES = 20
# A daily backup counts as late after this long.
BACKUP_LATE_AFTER = timedelta(hours=26)
UNDELIVERED = (
    NotificationDelivery.State.FAILED,
    NotificationDelivery.State.EXPIRED,
    NotificationDelivery.State.NO_DEVICE,
)


def _job(name, state, now):
    job = JOBS[name]
    return {
        "name": name,
        "label": job.label,
        "every_seconds": int(job.every.total_seconds()),
        "late": is_late(name, state, now),
        "last_started_at": state.last_started_at if state else None,
        "last_finished_at": state.last_finished_at if state else None,
        "last_status": state.last_status if state else "",
        "last_summary": state.last_summary if state else "",
        "last_error": state.last_error if state else "",
        "failures_in_a_row": state.failures_in_a_row if state else 0,
    }


def _backup(backup, now):
    if backup is None:
        return {"last": None, "late": True}
    return {
        "last": {
            "finished_at": backup.finished_at,
            "succeeded": backup.succeeded,
            "size_bytes": backup.size_bytes,
            "note": backup.note,
        },
        "late": not backup.succeeded or now - backup.finished_at > BACKUP_LATE_AFTER,
    }


def _deliveries(now):
    recent = NotificationDelivery.objects.filter(
        created_at__gte=now - timedelta(days=DELIVERY_DAYS), state__in=UNDELIVERED
    )
    counts = dict(recent.values("state").annotate(count=Count("pk")).values_list("state", "count"))
    latest = recent.select_related("notification").order_by("-created_at")[
        :LATEST_FAILED_DELIVERIES
    ]
    return {
        "days": DELIVERY_DAYS,
        "counts": {state: counts.get(state, 0) for state in UNDELIVERED},
        "latest": [
            {
                "kind": delivery.notification.kind,
                "channel": delivery.channel,
                "state": delivery.state,
                "attempts": delivery.attempts,
                "last_error": delivery.last_error,
                "created_at": delivery.created_at,
            }
            for delivery in latest
        ],
    }


class FailuresView(ConsoleView):
    def get(self, request):
        now = timezone.now()
        states = JobState.objects.in_bulk(list(JOBS))
        return Response(
            {
                "jobs": [_job(name, states.get(name), now) for name in JOBS],
                "backup": _backup(BackupRun.objects.order_by("-finished_at").first(), now),
                "deliveries": _deliveries(now),
                "refused_changes": RefusedChange.objects.filter(
                    created_at__gte=now - timedelta(days=REFUSED_DAYS)
                ).count(),
                "server": health.server_health(),
                "database": health.database(),
            }
        )


def refused_data(refused):
    return {
        "id": str(refused.pk),
        "created_at": refused.created_at,
        "entity": refused.event.entity,
        "record_id": refused.event.record_id,
        "fields": refused.event.fields,
        "author": {"id": str(refused.author_id), "full_name": refused.author.full_name},
    }


class RefusedChangesView(ConsoleListView):
    """GET: offline changes the server refused (kept 50 days), newest first; what was typed
    is opened one at a time by owners."""

    def get(self, request):
        return self.page_of(RefusedChange.objects.select_related("event", "author"), refused_data)


class RefusedChangeValuesView(ConsoleView):
    """GET: what the author had typed and what the server had then. Audited each time."""

    platform_permission = PlatformPermission.SEE_REFUSED_VALUES

    def get(self, request, pk):
        refused = get_object_or_404(RefusedChange.objects.select_related("event", "author"), pk=pk)
        record(actions.REFUSED_CHANGE_OPENED, target=refused, request=request)
        return Response(
            {**refused_data(refused), "typed": refused.values, "server": refused.server_values}
        )
