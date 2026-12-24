"""Scheduled commands and their runs. Each command runs its work inside `job_run(name)`, so the
console shows when it last ran, whether it failed, and when it is late."""

import sys
from contextlib import contextmanager
from dataclasses import dataclass, field
from datetime import timedelta

from django.utils import timezone

from monitoring import errors
from monitoring.models import JobRun, JobState, JobStatus
from monitoring.occurrences import server_occurrence
from monitoring.recording import MONITORING_DB, never_fails
from monitoring.scrub import scrubbed

MINUTE = timedelta(minutes=1)
HOUR = timedelta(hours=1)
DAY = timedelta(days=1)
WEEK = timedelta(days=7)
# Leeway before a job counts as late: a quarter of its interval, at least 5 minutes.
SMALLEST_LEEWAY = timedelta(minutes=5)
TEXT_LIMIT = 300


@dataclass(frozen=True)
class Job:
    label: str
    every: timedelta

    @property
    def late_after(self):
        return self.every + max(self.every / 4, SMALLEST_LEEWAY)

    @property
    def keeps_every_run(self):
        """Jobs running every few minutes keep only their failed runs."""
        return self.every >= HOUR


JOBS = {
    "run_billing": Job("Rent invoices, credits and late fees", DAY),
    "send_reminders": Job("Rent, lease and task reminders", DAY),
    "send_notifications": Job("Push notifications", MINUTE),
    "purge_notifications": Job("Delete notifications older than 12 months", DAY),
    "complete_account_deletions": Job("Erase accounts after their 30 days", DAY),
    "purge_sign_in_codes": Job("Delete old sign-in codes", DAY),
    "purge_idempotency_keys": Job("Delete old idempotency keys", DAY),
    "record_daily_stats": Job("Daily platform figures", DAY),
    "summarise_app_versions": Job("App versions in use", WEEK),
    "purge_monitoring": Job("Delete old errors, timings and job runs", DAY),
}


@dataclass
class Run:
    """What a running job reports about itself: set `summary` to say what it did."""

    name: str
    started_at: object = field(default_factory=timezone.now)
    summary: str = ""


@contextmanager
def job_run(name):
    run = Run(name)
    _started(run)
    try:
        yield run
    except Exception as error:
        _finished(run, JobStatus.FAILED, error=f"{type(error).__name__}: {error}")
        _record_error(name, sys.exc_info())
        raise
    _finished(run, JobStatus.OK)


@never_fails
def _record_error(name, exc_info):
    errors.record(server_occurrence(exc_info, endpoint=f"job {name}"))


@never_fails
def _started(run):
    JobState.objects.using(MONITORING_DB).update_or_create(
        name=run.name,
        defaults={"last_started_at": run.started_at, "last_status": JobStatus.RUNNING},
    )


@never_fails
def _finished(run, status, error=""):
    now = timezone.now()
    error = scrubbed(error, TEXT_LIMIT)
    summary = run.summary[:TEXT_LIMIT]
    states = JobState.objects.using(MONITORING_DB)
    state = states.filter(name=run.name).first() or JobState(name=run.name)
    state.last_finished_at = now
    state.last_status = status
    state.last_summary = summary
    state.last_error = error
    state.failures_in_a_row = state.failures_in_a_row + 1 if status == JobStatus.FAILED else 0
    state.save(using=MONITORING_DB)
    job = JOBS.get(run.name)
    if status == JobStatus.FAILED or job is None or job.keeps_every_run:
        JobRun.objects.using(MONITORING_DB).create(
            job=run.name,
            started_at=run.started_at,
            finished_at=now,
            status=status,
            summary=summary,
            error=error,
        )


def is_late(name, state, now):
    """Whether a job has not started within its interval and leeway."""
    job = JOBS[name]
    started = state.last_started_at if state is not None else None
    return started is None or now - started > job.late_after
