"""The Errors, Performance and Failures pages, read from what monitoring recorded. Records are
made here on the test's own connection (recording stays off)."""

import uuid
from datetime import timedelta

import pytest
from django.urls import reverse
from django.utils import timezone

from accounts.models import User
from audit import actions
from audit.models import AuditEvent
from console.models import PlatformRole
from console.tests.conftest import console_client
from monitoring.models import BackupRun, EndpointHour, ErrorGroup, JobState, JobStatus, SlowRequest
from sync.models import ChangeEvent, RefusedChange

pytestmark = pytest.mark.django_db


@pytest.fixture
def support(make_member):
    return console_client(make_member())


def error(kind="RuntimeError", status=ErrorGroup.Status.OPEN, minutes_ago=0):
    seen = timezone.now() - timedelta(minutes=minutes_ago)
    return ErrorGroup.objects.create(
        source="server",
        fingerprint=uuid.uuid4().hex,
        kind=kind,
        first_seen_at=seen,
        last_seen_at=seen,
        status=status,
    )


def test_open_errors_come_last_seen_first(support):
    older, newer = error("KeyError", minutes_ago=5), error("ValueError")
    error("Fixed", status=ErrorGroup.Status.RESOLVED)

    results = support.get(reverse("console-errors")).json()["results"]

    assert [item["id"] for item in results] == [str(newer.pk), str(older.pk)]


def test_support_resolves_and_reopens_an_error(support):
    group = error()

    resolved = support.post(reverse("console-resolve-error", args=[group.pk])).json()
    reopened = support.post(reverse("console-reopen-error", args=[group.pk])).json()

    assert resolved["status"] == "resolved"
    assert resolved["resolved_by"] == "Team Member"
    assert reopened["status"] == "open"
    assert AuditEvent.objects.filter(action=actions.ERROR_RESOLVED).count() == 1


def test_endpoints_show_where_the_time_went(support):
    hour = timezone.now().replace(minute=0, second=0, microsecond=0)
    EndpointHour.objects.create(
        hour=hour,
        method="GET",
        route="/api/v1/balances",
        requests=10,
        total_ms=9000,
        max_ms=2400,
        bands=[0, 0, 0, 2, 6, 2, 0, 0],
    )
    EndpointHour.objects.create(
        hour=hour - timedelta(hours=1),
        method="GET",
        route="/api/v1/balances",
        requests=10,
        total_ms=1000,
        max_ms=90,
        server_errors=1,
        bands=[5, 5, 0, 0, 0, 0, 0, 0],
    )
    EndpointHour.objects.create(
        hour=hour,
        method="GET",
        route="/api/v1/me",
        requests=4,
        total_ms=80,
        max_ms=30,
        bands=[4, 0, 0, 0, 0, 0, 0, 0],
    )

    page = support.get(reverse("console-performance")).json()

    balances = page["endpoints"][0]
    assert (balances["route"], balances["requests"], balances["average_ms"]) == (
        "/api/v1/balances",
        20,
        500,
    )
    # Bands added up: [5, 5, 0, 2, 6, 2, 0, 0]; the 10th request is in the 100 ms band, the
    # 19th in the 2,500 ms band.
    assert (balances["p50_ms"], balances["p95_ms"], balances["server_errors"]) == (100, 2500, 1)
    assert page["requests"] == 24
    assert page["database"]["size_bytes"] > 0


def test_slow_requests_are_listed_with_their_request_id(support):
    SlowRequest.objects.create(
        occurred_at=timezone.now(),
        method="POST",
        route="/api/v1/imports",
        status=201,
        duration_ms=4200,
        request_id="abc123",
    )

    results = support.get(reverse("console-slow-requests")).json()["results"]

    assert results[0]["request_id"] == "abc123"


def test_failures_show_late_jobs_backups_and_server_health(support):
    JobState.objects.create(
        name="run_billing",
        last_started_at=timezone.now() - timedelta(hours=2),
        last_finished_at=timezone.now(),
        last_status=JobStatus.FAILED,
        failures_in_a_row=2,
    )
    BackupRun.objects.create(finished_at=timezone.now() - timedelta(days=2), succeeded=True)

    page = support.get(reverse("console-failures")).json()

    jobs = {job["name"]: job for job in page["jobs"]}
    assert (jobs["run_billing"]["late"], jobs["run_billing"]["failures_in_a_row"]) == (False, 2)
    assert jobs["send_reminders"]["late"] is True
    assert page["backup"]["late"] is True
    assert page["server"]["disk"]["free_bytes"] > 0


@pytest.fixture
def refused():
    author = User.objects.create_user(phone="+250788370001", full_name="Field Agent")
    event = ChangeEvent.objects.create(
        entity="tenants", record_id=str(uuid.uuid4()), kind="rejected", fields=["full_name"]
    )
    change = RefusedChange(event=event, author=author)
    change.values = {"full_name": "Typed offline"}
    change.server_values = {"full_name": "Changed on the server"}
    change.save()
    return change


def test_refused_changes_are_listed_without_what_was_typed(support, refused):
    results = support.get(reverse("console-refused-changes")).json()["results"]

    assert results[0]["author"]["full_name"] == "Field Agent"
    assert "Typed offline" not in str(results)


def test_only_owners_open_what_was_typed_and_it_is_audited(support, make_member, refused):
    owner = console_client(make_member(role=PlatformRole.OWNER))
    url = reverse("console-refused-change", args=[refused.pk])

    assert support.get(url).status_code == 403
    assert owner.get(url).json()["typed"] == {"full_name": "Typed offline"}
    assert AuditEvent.objects.filter(action=actions.REFUSED_CHANGE_OPENED).count() == 1


@pytest.mark.parametrize(
    ("name", "queries"),
    [
        # Session, account, member, the page, then the session renewal.
        ("console-errors", 7),
        ("console-slow-requests", 7),
        ("console-refused-changes", 7),
    ],
)
def test_query_counts_of_the_lists(support, name, queries, django_assert_num_queries):
    author = User.objects.create_user(phone="+250788370002", full_name="Agent")
    for number in range(3):
        error(f"Error{number}")
        SlowRequest.objects.create(
            occurred_at=timezone.now(),
            method="GET",
            route=f"/r{number}",
            status=200,
            duration_ms=1500,
        )
        event = ChangeEvent.objects.create(
            entity="units", record_id=str(uuid.uuid4()), kind="rejected", fields=["name"]
        )
        change = RefusedChange(event=event, author=author)
        change.values = {"name": "A"}
        change.save()

    with django_assert_num_queries(queries):
        response = support.get(reverse(name))

    assert len(response.json()["results"]) == 3
