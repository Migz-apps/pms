"""Server errors logged with their exception land in groups on the console's Errors page."""

import logging
from datetime import timedelta

import pytest
from django.db import transaction
from django.utils import timezone
from rest_framework.test import APIClient

from accounts.models import User
from accounts.views import AccountView
from monitoring.models import ErrorEvent, ErrorGroup, Source
from monitoring.tests.conftest import recorded, uses_recording

logger = logging.getLogger("pms.tests")


def fail(message="Something broke"):
    raise RuntimeError(message)


def log_failure(message="Something broke"):
    try:
        fail(message)
    except RuntimeError:
        logger.exception("Failed")


@uses_recording
def test_a_logged_error_is_recorded_in_a_group(recording):
    log_failure()

    group = recorded(ErrorGroup).get()
    assert group.source == Source.SERVER
    assert group.kind == "RuntimeError"
    assert group.title == "Something broke"
    assert group.location.startswith("monitoring/tests/test_server_errors.py:")
    assert group.location.endswith(" in fail")
    assert group.status == ErrorGroup.Status.OPEN
    assert "Traceback" in recorded(ErrorEvent).get().stack


@uses_recording
def test_the_same_error_again_adds_to_its_group(recording):
    log_failure("First message")
    log_failure("Other words, same place")

    group = recorded(ErrorGroup).get()
    assert group.occurrences == 2
    assert group.title == "Other words, same place"
    assert recorded(ErrorEvent).count() == 2


@uses_recording
def test_an_error_elsewhere_starts_another_group(recording):
    log_failure()
    try:
        {}["missing"]
    except KeyError:
        logger.exception("Failed")

    assert recorded(ErrorGroup).count() == 2


def sign_up_then_fail():
    with transaction.atomic():
        User.objects.create_user(phone="+250788555001")
        try:
            fail()
        except RuntimeError:
            logger.exception("Failed")
            raise


@uses_recording
def test_the_record_survives_the_rollback_of_what_failed(recording):
    accounts = User.objects.count()

    with pytest.raises(RuntimeError):
        sign_up_then_fail()

    assert User.objects.count() == accounts
    assert recorded(ErrorGroup).count() == 1


@uses_recording
def test_phone_numbers_and_emails_are_never_stored(recording):
    log_failure("No account for +250788123456 or someone@example.com")

    event = recorded(ErrorEvent).get()
    assert "788123456" not in event.message + event.stack
    assert "example.com" not in event.message + event.stack


@uses_recording
def test_an_error_after_it_was_resolved_comes_back(recording):
    log_failure()
    # Earlier than the next occurrence even on Windows' coarse clock.
    resolved_at = timezone.now() - timedelta(seconds=1)
    recorded(ErrorGroup).update(status=ErrorGroup.Status.RESOLVED, resolved_at=resolved_at)

    log_failure()

    group = recorded(ErrorGroup).get()
    assert group.status == ErrorGroup.Status.OPEN
    assert group.came_back_at > resolved_at


@uses_recording
def test_a_late_report_of_an_older_occurrence_does_not_reopen_it(recording):
    log_failure()
    recorded(ErrorGroup).update(
        status=ErrorGroup.Status.RESOLVED, resolved_at=timezone.now() + timedelta(minutes=5)
    )

    log_failure()

    group = recorded(ErrorGroup).get()
    assert group.status == ErrorGroup.Status.RESOLVED
    assert group.came_back_at is None


@uses_recording
def test_an_unhandled_api_error_keeps_its_endpoint_request_and_person(recording, monkeypatch):
    user = User.objects.create_user(phone="+250788555002")
    monkeypatch.setattr(AccountView, "get_object", lambda view: fail())
    client = APIClient()
    client.force_authenticate(user)

    response = client.get("/api/v1/me", HTTP_X_REQUEST_ID="trace-me-1")

    assert response.status_code == 500
    event = recorded(ErrorEvent).get()
    assert event.endpoint == "GET /api/v1/me"
    assert event.request_id == "trace-me-1"
    assert event.user_id == user.pk


@uses_recording
def test_nothing_is_recorded_while_recording_is_off():
    log_failure()

    assert not recorded(ErrorGroup).exists()
