"""Signing in to the console: password first, then the code sent to the same phone or email."""

from datetime import timedelta

import pytest
from django.urls import reverse
from django.utils import timezone
from rest_framework.test import APIClient

from accounts.models import DeviceToken, User
from audit import actions
from audit.models import AuditEvent
from console.models import PlatformMember
from console.signin import FAILURES_PER_ACCOUNT
from console.tests.conftest import PASSWORD, console_client

pytestmark = pytest.mark.django_db

PASSWORD_STEP = reverse("console-password")
CODE_STEP = reverse("console-code")
ME = reverse("console-me")


def password_step(client, identifier, password=PASSWORD):
    return client.post(PASSWORD_STEP, {"identifier": identifier, "password": password})


def sign_in(client, identifier, sent_codes):
    challenge = password_step(client, identifier).json()["challenge"]
    _destination, code = sent_codes[-1]
    return client.post(CODE_STEP, {"challenge": challenge, "code": code})


def test_the_password_then_the_code_open_a_session(make_member, sent_codes):
    user = make_member(phone="+250788300001")
    client = APIClient()

    first = password_step(client, "0788 300 001")
    assert first.status_code == 202
    assert sent_codes[-1][0] == "+250788300001"
    challenge = first.json()["challenge"]
    second = client.post(CODE_STEP, {"challenge": challenge, "code": sent_codes[-1][1]})

    assert second.status_code == 200
    body = second.json()
    assert body["me"]["role"] == "support"
    assert body["me"]["contact"] == "+250******001"
    assert body["csrf_token"]
    assert client.get(ME).status_code == 200
    assert AuditEvent.objects.filter(action=actions.PLATFORM_SIGNED_IN, actor_id=user.pk).exists()


def test_an_email_account_gets_its_code_by_email(make_member, sent_codes):
    make_member(email="team@example.com")

    response = sign_in(APIClient(), "team@Example.COM", sent_codes)

    assert response.status_code == 200
    assert sent_codes[-1][0] == "team@example.com"


def test_wrong_passwords_and_unknown_accounts_get_the_same_answer(make_member, sent_codes):
    make_member(phone="+250788300002")
    User.objects.create_user(phone="+250788300003")  # an app account, no password

    answers = [
        password_step(APIClient(), "+250788300002", "not-the-password"),
        password_step(APIClient(), "+250788300003"),
        password_step(APIClient(), "+250788300009"),
    ]

    assert {response.status_code for response in answers} == {400}
    assert {response.json()["code"] for response in answers} == {"validation_error"}
    assert {response.json()["errors"][0]["code"] for response in answers} == {"wrong_password"}
    assert not sent_codes


def test_too_many_wrong_passwords_make_the_account_wait(make_member):
    make_member(phone="+250788300004")
    for _ in range(FAILURES_PER_ACCOUNT):
        password_step(APIClient(), "+250788300004", "not-the-password")

    response = password_step(APIClient(), "+250788300004")

    assert response.status_code == 429
    assert response.json()["code"] == "too_many_tries"


def test_a_wrong_code_does_not_sign_in(make_member, sent_codes):
    make_member(phone="+250788300005")
    client = APIClient()
    challenge = password_step(client, "+250788300005").json()["challenge"]

    response = client.post(CODE_STEP, {"challenge": challenge, "code": "000000"})

    assert response.status_code == 400
    assert client.get(ME).status_code == 401


def test_someone_removed_between_the_steps_is_not_signed_in(make_member, sent_codes):
    user = make_member(phone="+250788300006")
    client = APIClient()
    challenge = password_step(client, "+250788300006").json()["challenge"]
    PlatformMember.objects.filter(user=user).delete()

    response = client.post(CODE_STEP, {"challenge": challenge, "code": sent_codes[-1][1]})

    assert response.status_code == 400


def test_the_sign_in_steps_need_the_csrf_token(make_member):
    make_member(phone="+250788300007")
    client = APIClient(enforce_csrf_checks=True)

    refused = password_step(client, "+250788300007")
    token = client.get(reverse("console-csrf")).json()["csrf_token"]
    body = {"identifier": "+250788300007", "password": PASSWORD}
    accepted = client.post(PASSWORD_STEP, body, HTTP_X_CSRFTOKEN=token)

    assert refused.status_code == 403
    assert accepted.status_code == 202


def test_phone_tokens_never_reach_the_console(make_member):
    _device, token = DeviceToken.objects.create(user=make_member())
    client = APIClient()
    client.credentials(HTTP_AUTHORIZATION=f"Bearer {token}")

    assert client.get(ME).status_code == 401


def test_a_session_ends_12_hours_after_signing_in(make_member):
    started = timezone.now() - timedelta(hours=12, minutes=1)

    assert console_client(make_member(), signed_in_at=started).get(ME).status_code == 401


def test_a_session_not_made_by_the_console_sign_in_is_refused(make_member):
    client = APIClient()
    client.force_login(make_member())

    assert client.get(ME).status_code == 401


def test_accounts_outside_the_team_are_refused(db):
    user = User.objects.create_user(phone="+250788300008")

    assert console_client(user).get(ME).status_code == 401


def test_signing_out_ends_the_session(make_member):
    client = console_client(make_member())

    assert client.post(reverse("console-sign-out")).status_code == 204
    assert client.get(ME).status_code == 401


def test_wrong_current_passwords_stay_counted(make_member):
    client = console_client(make_member())
    url = reverse("console-change-password")
    wrong = {"current_password": "not-the-password", "new_password": "another-long-one-42"}

    for _ in range(FAILURES_PER_ACCOUNT):
        client.post(url, wrong)
    right = client.post(url, {**wrong, "current_password": PASSWORD})

    assert right.status_code == 429


def test_changing_the_password(make_member):
    user = make_member(phone="+250788300010")
    client = console_client(user)
    url = reverse("console-change-password")

    wrong = client.post(url, {"current_password": "nope", "new_password": "x" * 20})
    short = client.post(url, {"current_password": PASSWORD, "new_password": "short"})
    done = client.post(url, {"current_password": PASSWORD, "new_password": "another-long-one-42"})

    assert (wrong.status_code, short.status_code, done.status_code) == (400, 400, 204)
    assert client.get(ME).status_code == 200
    assert password_step(APIClient(), "+250788300010").status_code == 400
    assert password_step(APIClient(), "+250788300010", "another-long-one-42").status_code == 202
