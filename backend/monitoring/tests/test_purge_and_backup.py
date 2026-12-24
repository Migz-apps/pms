"""Old monitoring records are deleted daily; backups are reported by the backup script.

These tests write on the test's own connection (recording stays off), so everything is
rolled back at the end."""

import io
from datetime import timedelta

import pytest
from django.core.management import call_command
from django.utils import timezone

from monitoring.management.commands.purge_monitoring import EVENTS_PER_GROUP
from monitoring.models import (
    BackupRun,
    EndpointHour,
    ErrorEvent,
    ErrorGroup,
    JobRun,
    JobStatus,
    SlowRequest,
)

pytestmark = pytest.mark.django_db


def group(status, last_seen_at):
    return ErrorGroup.objects.create(
        source="server",
        fingerprint=f"{status}-{last_seen_at.isoformat()}",
        kind="RuntimeError",
        first_seen_at=last_seen_at,
        last_seen_at=last_seen_at,
        status=status,
    )


def purge():
    call_command("purge_monitoring", stdout=io.StringIO())


def test_old_records_go_and_recent_ones_stay():
    now = timezone.now()
    old = now - timedelta(days=91)
    resolved_old = group(ErrorGroup.Status.RESOLVED, old)
    open_old = group(ErrorGroup.Status.OPEN, old)
    ErrorEvent.objects.create(group=open_old, occurred_at=old)
    ErrorEvent.objects.create(group=open_old, occurred_at=now)
    EndpointHour.objects.create(hour=old, method="GET", route="/old", bands=[1])
    EndpointHour.objects.create(hour=now, method="GET", route="/new", bands=[1])
    for days in (31, 29):
        SlowRequest.objects.create(
            occurred_at=now - timedelta(days=days),
            method="GET",
            route="/slow",
            status=200,
            duration_ms=1200,
        )
    JobRun.objects.create(job="run_billing", started_at=old, finished_at=old, status=JobStatus.OK)
    BackupRun.objects.create(finished_at=old, succeeded=True)

    purge()

    assert not ErrorGroup.objects.filter(pk=resolved_old.pk).exists()
    assert ErrorEvent.objects.get().group == open_old
    assert list(EndpointHour.objects.values_list("route", flat=True)) == ["/new"]
    assert SlowRequest.objects.count() == 1
    assert not JobRun.objects.exists()
    assert not BackupRun.objects.exists()


def test_each_group_keeps_its_latest_occurrences_only():
    now = timezone.now()
    busy = group(ErrorGroup.Status.OPEN, now)
    for minutes in range(EVENTS_PER_GROUP + 2):
        ErrorEvent.objects.create(group=busy, occurred_at=now - timedelta(minutes=minutes))

    purge()

    kept = ErrorEvent.objects.filter(group=busy)
    assert kept.count() == EVENTS_PER_GROUP
    assert min(kept.values_list("occurred_at", flat=True)) == now - timedelta(minutes=49)


def test_the_backup_script_reports_each_backup():
    call_command("record_backup", "--size-bytes", "2048", stdout=io.StringIO())
    call_command("record_backup", "--failed", "--note", "Disk full", stdout=io.StringIO())

    backups = BackupRun.objects.order_by("finished_at")
    assert [(b.succeeded, b.size_bytes, b.note) for b in backups] == [
        (True, 2048, ""),
        (False, None, "Disk full"),
    ]
