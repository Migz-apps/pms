from datetime import timedelta

from django.core.management.base import BaseCommand
from django.db import connection
from django.utils import timezone

from monitoring.jobs import job_run
from monitoring.models import (
    BackupRun,
    EndpointHour,
    ErrorEvent,
    ErrorGroup,
    JobRun,
    SlowRequest,
)

KEPT_FOR = timedelta(days=90)
SLOW_REQUESTS_KEPT_FOR = timedelta(days=30)
# Occurrences kept per error group: enough to see a pattern, however often it happens.
EVENTS_PER_GROUP = 50

DELETE_EXTRA_EVENTS = """
DELETE FROM monitoring_errorevent WHERE id IN (
    SELECT id FROM (
        SELECT id, row_number() OVER (PARTITION BY group_id ORDER BY occurred_at DESC) AS rank
        FROM monitoring_errorevent
    ) AS ranked
    WHERE rank > %s
)
"""


class Command(BaseCommand):
    help = (
        "Delete monitoring records past their time: errors, timings, job runs and backups "
        "after 90 days, slow requests after 30; open errors stay. Run daily (scheduled task "
        "in production)."
    )

    def handle(self, *args, **options):
        with job_run("purge_monitoring") as run:
            now = timezone.now()
            before = now - KEPT_FOR
            deleted = {
                "error groups": ErrorGroup.objects.filter(
                    status=ErrorGroup.Status.RESOLVED, last_seen_at__lt=before
                ).delete()[0],
                "occurrences": ErrorEvent.objects.filter(occurred_at__lt=before).delete()[0],
                "hourly timings": EndpointHour.objects.filter(hour__lt=before).delete()[0],
                "slow requests": SlowRequest.objects.filter(
                    occurred_at__lt=now - SLOW_REQUESTS_KEPT_FOR
                ).delete()[0],
                "job runs": JobRun.objects.filter(started_at__lt=before).delete()[0],
                "backups": BackupRun.objects.filter(finished_at__lt=before).delete()[0],
            }
            with connection.cursor() as cursor:
                cursor.execute(DELETE_EXTRA_EVENTS, [EVENTS_PER_GROUP])
                deleted["occurrences"] += cursor.rowcount
            run.summary = ", ".join(f"{count} {name}" for name, count in deleted.items())
            self.stdout.write(f"Deleted {run.summary}.")
