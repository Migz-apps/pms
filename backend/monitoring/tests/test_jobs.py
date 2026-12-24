"""Scheduled commands record their runs: the latest one, failures, and when a job is late."""

import io
from datetime import timedelta

import pytest
from django.core.management import call_command
from django.utils import timezone

from monitoring.jobs import JOBS, is_late, job_run
from monitoring.models import ErrorEvent, ErrorGroup, JobRun, JobState, JobStatus
from monitoring.tests.conftest import recorded, uses_recording


@uses_recording
def test_a_run_is_recorded_with_what_it_did(recording):
    with job_run("run_billing") as run:
        run.summary = "Issued 3 rent invoices and credits, and 0 late fees."

    state = recorded(JobState).get(name="run_billing")
    assert state.last_status == JobStatus.OK
    assert state.last_summary.startswith("Issued 3")
    assert state.last_finished_at >= state.last_started_at
    assert recorded(JobRun).get().status == JobStatus.OK


@uses_recording
def test_a_failed_run_is_recorded_and_still_fails(recording):
    for _ in range(2):
        with pytest.raises(ValueError, match="bad lease"), job_run("send_reminders"):
            raise ValueError("bad lease")

    state = recorded(JobState).get(name="send_reminders")
    assert (state.last_status, state.failures_in_a_row) == (JobStatus.FAILED, 2)
    assert state.last_error == "ValueError: bad lease"
    assert recorded(JobRun).filter(status=JobStatus.FAILED).count() == 2
    assert recorded(ErrorGroup).get().occurrences == 2
    assert recorded(ErrorEvent).first().endpoint == "job send_reminders"


@uses_recording
def test_a_success_ends_the_run_of_failures(recording):
    with pytest.raises(ValueError, match="bad lease"), job_run("run_billing"):
        raise ValueError("bad lease")
    with job_run("run_billing"):
        pass

    assert recorded(JobState).get(name="run_billing").failures_in_a_row == 0


@uses_recording
def test_a_job_running_every_minute_keeps_only_its_failures(recording):
    with job_run("send_notifications"):
        pass
    with pytest.raises(RuntimeError), job_run("send_notifications"):
        raise RuntimeError("Firebase is down")

    assert list(recorded(JobRun).values_list("status", flat=True)) == [JobStatus.FAILED]


@uses_recording
def test_the_existing_commands_record_their_runs(recording):
    call_command("purge_sign_in_codes", stdout=io.StringIO())
    call_command("purge_monitoring", stdout=io.StringIO())

    names = set(recorded(JobState).values_list("name", flat=True))
    assert names == {"purge_sign_in_codes", "purge_monitoring"}


def test_a_job_is_late_once_its_interval_and_leeway_have_passed():
    now = timezone.now()
    daily = JobState(name="run_billing", last_started_at=now - timedelta(hours=29))
    minute = JobState(name="send_notifications", last_started_at=now - timedelta(minutes=7))

    assert not is_late("run_billing", daily, now)
    assert is_late("run_billing", JobState(last_started_at=now - timedelta(hours=31)), now)
    assert is_late("send_notifications", minute, now)
    assert is_late("record_daily_stats", None, now)
    assert JOBS["summarise_app_versions"].late_after == timedelta(days=8, hours=18)
