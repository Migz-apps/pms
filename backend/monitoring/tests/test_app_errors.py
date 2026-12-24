"""Errors and crashes reported by the phone app and the console (POST /api/v1/app-errors)."""

import pytest
from rest_framework.test import APIClient

from accounts.models import User
from monitoring.models import ErrorEvent, ErrorGroup, Source
from monitoring.tests.conftest import recorded, uses_recording
from monitoring.views import REPORTS_PER_REQUEST, AppErrorThrottle

URL = "/api/v1/app-errors"
DART_STACK = (
    "#0      List.[] (dart:core-patch/growable_array.dart:264:36)\n"
    "#1      HomePage.build (package:pms/ui/dashboard/home_page.dart:42:7)\n"
    "#2      StatelessElement.build (package:flutter/src/widgets/framework.dart:5800:49)"
)


def report(**fields):
    return {
        "platform": "android",
        "app_version": "0.2.0",
        "app_build": 7,
        "kind": "RangeError",
        "message": "RangeError (index): Invalid value: Not in inclusive range 0..2: 3",
        "stack": DART_STACK,
        "occurred_at": "2026-12-24T10:00:00Z",
        **fields,
    }


def send(*reports, client=None):
    return (client or APIClient()).post(URL, {"reports": list(reports)}, format="json")


@uses_recording
def test_a_report_is_recorded_with_its_place_in_our_code(recording):
    response = send(report())

    assert response.status_code == 202
    assert response.json() == {"received": 1}
    group = recorded(ErrorGroup).get()
    assert group.source == Source.ANDROID
    assert group.kind == "RangeError"
    assert group.location == "package:pms/ui/dashboard/home_page.dart:HomePage.build"
    event = recorded(ErrorEvent).get()
    assert (event.app_version, event.app_build, event.user_id) == ("0.2.0", 7, None)


@uses_recording
def test_a_signed_in_report_names_the_person(recording):
    user = User.objects.create_user(phone="+250788555003")
    client = APIClient()
    client.force_authenticate(user)

    send(report(), client=client)

    assert recorded(ErrorEvent).get().user_id == user.pk


@uses_recording
def test_the_same_crash_from_two_phones_is_one_group(recording):
    send(report(), report(app_build=8, message="RangeError: other index 5"))

    assert recorded(ErrorGroup).get().occurrences == 2


@uses_recording
def test_reports_without_our_frames_are_grouped_by_their_message(recording):
    minified = report(platform="web", stack="at a.b (main.dart.js:1:2345)")

    send(minified, {**minified, "message": minified["message"].replace("3", "4")})

    group = recorded(ErrorGroup).get()
    assert (group.source, group.occurrences, group.location) == (Source.WEB, 2, "")


@uses_recording
def test_typed_contacts_are_removed(recording):
    send(report(message="FormatException: 0788 123 456 is not an email: a@b.rw"))

    message = recorded(ErrorEvent).get().message
    assert message == "FormatException: [number] is not an email: [email]"


@pytest.mark.django_db
@pytest.mark.parametrize(
    "body",
    [
        {"reports": []},
        {"reports": [report()] * (REPORTS_PER_REQUEST + 1)},
        {"reports": [report(platform="server")]},
        {"reports": [report(stack="x" * 50_001)]},
    ],
)
def test_bad_reports_are_refused(body):
    response = APIClient().post(URL, body, format="json")

    assert response.status_code == 400


@uses_recording
def test_a_flood_is_slowed_down(recording, monkeypatch):
    monkeypatch.setattr(AppErrorThrottle, "rate", "2/hour")

    codes = [send(report()).status_code for _ in range(3)]

    assert codes == [202, 202, 429]
