"""A member without a password (new, or reset) proves the phone or email with a code and
chooses one."""

import pytest
from django.urls import reverse
from rest_framework.test import APIClient

from accounts.codes import MAX_FAILED_ATTEMPTS
from audit import actions
from audit.models import AuditEvent

pytestmark = pytest.mark.django_db

SETUP = reverse("console-setup")
CHOOSE = reverse("console-choose-password")
NEW_PASSWORD = "my-own-long-password"


def ask_code(client, identifier):
    return client.post(SETUP, {"identifier": identifier})


def test_a_new_member_chooses_a_password_and_is_signed_in(make_member, sent_codes):
    user = make_member(phone="+250788310001", password=None)
    client = APIClient()

    challenge = ask_code(client, "+250788310001").json()["challenge"]
    code = sent_codes[-1][1]
    response = client.post(CHOOSE, {"challenge": challenge, "code": code, "password": NEW_PASSWORD})

    assert response.status_code == 200
    user.refresh_from_db()
    assert user.check_password(NEW_PASSWORD)
    assert client.get(reverse("console-me")).status_code == 200
    assert AuditEvent.objects.filter(action=actions.PLATFORM_PASSWORD_SET).count() == 1


def test_a_weak_password_is_refused_without_using_up_the_code(make_member, sent_codes):
    make_member(phone="+250788310002", password=None)
    client = APIClient()
    challenge = ask_code(client, "+250788310002").json()["challenge"]
    code = sent_codes[-1][1]

    weak = client.post(CHOOSE, {"challenge": challenge, "code": code, "password": "short"})
    good = client.post(CHOOSE, {"challenge": challenge, "code": code, "password": NEW_PASSWORD})

    assert (weak.status_code, good.status_code) == (400, 200)


@pytest.mark.parametrize("has_account", [True, False])
def test_others_get_the_same_answer_and_no_code(make_member, sent_codes, has_account):
    if has_account:
        make_member(phone="+250788310003")  # already has a password

    response = ask_code(APIClient(), "+250788310003")

    assert response.status_code == 202
    assert set(response.json()) == {"challenge", "expires_in", "resend_after"}
    assert not sent_codes


def test_a_made_up_challenge_cannot_set_a_password(make_member):
    make_member(phone="+250788310004")
    client = APIClient()
    challenge = ask_code(client, "+250788310004").json()["challenge"]

    response = client.post(
        CHOOSE, {"challenge": challenge, "code": "123456", "password": NEW_PASSWORD}
    )

    assert response.status_code == 400


def test_wrong_codes_stay_counted_and_wear_the_code_out(make_member, sent_codes):
    make_member(phone="+250788310006", password=None)
    client = APIClient()
    challenge = ask_code(client, "+250788310006").json()["challenge"]
    code = sent_codes[-1][1]
    wrong = "111111" if code != "111111" else "222222"

    for _ in range(MAX_FAILED_ATTEMPTS):
        client.post(CHOOSE, {"challenge": challenge, "code": wrong, "password": NEW_PASSWORD})
    right = client.post(CHOOSE, {"challenge": challenge, "code": code, "password": NEW_PASSWORD})

    assert right.status_code == 400


def test_without_a_password_the_password_step_refuses(make_member, sent_codes):
    make_member(phone="+250788310005", password=None)

    response = APIClient().post(
        reverse("console-password"), {"identifier": "+250788310005", "password": "anything-long"}
    )

    assert response.status_code == 400
    assert not sent_codes
