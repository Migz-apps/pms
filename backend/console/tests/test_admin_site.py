"""The Django admin: no sign-in page of its own, only console sessions, 12 hours at most."""

from datetime import timedelta

import pytest
from django.utils import timezone

from console.tests.conftest import console_client

pytestmark = pytest.mark.django_db


def test_the_admin_sign_in_page_sends_people_to_the_console(client, settings):
    settings.CONSOLE_URL = "/"

    response = client.get("/admin/login/")

    assert response.status_code == 302
    assert response["Location"] == "/"


def test_the_founding_owner_reaches_the_admin_from_a_console_session(founding_owner):
    assert console_client(founding_owner).get("/admin/").status_code == 200


def test_a_console_session_older_than_12_hours_is_refused(founding_owner):
    started = timezone.now() - timedelta(hours=13)

    response = console_client(founding_owner, signed_in_at=started).get("/admin/")

    assert response.status_code == 302


def test_support_members_do_not_reach_the_admin(make_member):
    assert console_client(make_member()).get("/admin/").status_code == 302
