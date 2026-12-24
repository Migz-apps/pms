"""Phone app versions: the app says its version when it changes, a weekly job counts the
versions in use, and owners set a minimum below which the app is asked to update."""

import io

import pytest
from django.core.management import call_command
from django.urls import reverse
from rest_framework.test import APIClient

from accounts.models import DeviceToken, User
from audit import actions
from audit.models import AuditEvent
from console import versions
from console.models import AppVersionCount, AppVersionPolicy, PlatformRole
from console.tests.conftest import console_client

pytestmark = pytest.mark.django_db

REPORT = "/api/v1/auth/devices/current/app"
MINIMUM = reverse("console-minimum-version")


@pytest.fixture(autouse=True)
def _fresh_minimums():
    versions.forget_cached_minimums()
    yield
    versions.forget_cached_minimums()


def phone(build=None, phone_number="+250788380001"):
    """A signed-in phone (a real device token), with its app build when given."""
    user = User.objects.create_user(phone=phone_number)
    device, token = DeviceToken.objects.create(user=user)
    if build is not None:
        device.app_platform, device.app_version, device.app_build = "android", f"0.{build}.0", build
        device.save()
    client = APIClient()
    client.credentials(HTTP_AUTHORIZATION=f"Bearer {token}")
    return client, device


def test_the_app_says_its_version(db):
    client, device = phone()

    response = client.put(REPORT, {"platform": "android", "version": "0.3.0", "build": 3})

    assert response.json() == {"update_required": False}
    device.refresh_from_db()
    assert (device.app_platform, device.app_version, device.app_build) == ("android", "0.3.0", 3)
    assert device.app_reported_at is not None


def test_an_app_below_the_minimum_is_asked_to_update(db):
    client, _ = phone(build=2)
    AppVersionPolicy.objects.create(platform="android", minimum_build=3, minimum_version="0.3.0")

    refused = client.get("/api/v1/me")
    still_open = [
        client.put(REPORT, {"platform": "android", "version": "0.2.0", "build": 2}),
        client.post("/api/v1/app-errors", {"reports": []}, format="json"),
    ]

    assert refused.status_code == 426
    assert refused.json()["code"] == "app_update_required"
    assert still_open[0].json() == {"update_required": True}
    assert still_open[1].status_code == 400  # reached the view: the empty list is refused
    assert client.post("/api/v1/auth/sign-out").status_code == 204


def test_apps_that_never_said_their_version_are_let_through(db):
    client, _ = phone()
    AppVersionPolicy.objects.create(platform="android", minimum_build=3, minimum_version="0.3.0")

    assert client.get("/api/v1/me").status_code == 200


def test_owners_set_a_minimum_no_higher_than_the_newest_build(make_member):
    phone(build=5)
    owner = console_client(make_member(role=PlatformRole.OWNER))
    support = console_client(make_member())

    assert support.put(MINIMUM, {"platform": "android", "build": 4}).status_code == 403
    too_high = owner.put(MINIMUM, {"platform": "android", "build": 6, "version": "0.6.0"})
    set_ = owner.put(MINIMUM, {"platform": "android", "build": 4, "version": "0.4.0"})

    assert too_high.status_code == 400
    assert set_.json()["minimums"]["android"]["version"] == "0.4.0"
    assert AuditEvent.objects.filter(action=actions.MINIMUM_VERSION_SET).count() == 1
    removed = owner.put(MINIMUM, {"platform": "android", "build": None}, format="json")
    assert removed.json()["minimums"]["android"] is None


def test_the_weekly_count_of_versions_in_use(make_member):
    phone(build=5)
    phone(build=5, phone_number="+250788380002")
    phone(phone_number="+250788380003")

    call_command("summarise_app_versions", stdout=io.StringIO())
    call_command("summarise_app_versions", stdout=io.StringIO())

    counts = {(row.version, row.devices) for row in AppVersionCount.objects.all()}
    assert counts == {("0.5.0", 2), ("", 1)}
    page = console_client(make_member()).get(reverse("console-app-versions")).json()
    assert page["newest_builds"] == {"android": 5}
    assert len(page["history"][0]["counts"]) == 2
