import pytest
from django.urls import reverse
from rest_framework.test import APIClient

from accounts.models import DeviceToken, SignInCode, User
from audit.models import AuditEvent

PHONE = "+250788123456"
CODE_URL = reverse("auth-code")
SIGN_IN_URL = reverse("auth-sign-in")
ME_URL = reverse("me")


def ask_code(client, identifier=PHONE):
    return client.post(CODE_URL, {"identifier": identifier}, format="json")


def sign_in(client, sent_codes, identifier=PHONE, **extra):
    challenge = ask_code(client, identifier).json()["challenge"]
    code = sent_codes[-1][1]
    return client.post(SIGN_IN_URL, {"challenge": challenge, "code": code, **extra}, format="json")


@pytest.fixture
def client():
    return APIClient()


@pytest.mark.django_db
def test_a_code_is_sent_without_creating_an_account(client, sent_codes):
    response = ask_code(client, "0788 123 456")

    assert response.status_code == 202
    assert set(response.json()) == {"challenge", "expires_in", "resend_after"}
    assert sent_codes == [(PHONE, sent_codes[0][1])]
    assert len(sent_codes[0][1]) == 6
    assert not User.objects.exists()
    assert SignInCode.objects.get().code_hash != sent_codes[0][1]


@pytest.mark.django_db
def test_known_and_unknown_numbers_get_the_same_answer(client):
    User.objects.create_user(phone=PHONE)

    known = ask_code(client, PHONE).json()
    unknown = ask_code(client, "+250722654321").json()

    assert known.keys() == unknown.keys()
    assert known["expires_in"] == unknown["expires_in"]


@pytest.mark.django_db
def test_the_right_code_creates_the_account_and_signs_in(client, sent_codes):
    response = sign_in(client, sent_codes, device_name="Samsung A23", language="rw")

    assert response.status_code == 201
    body = response.json()
    assert body["created"] is True
    assert body["account"]["phone"] == PHONE
    assert body["account"]["preferred_language"] == "rw"
    device = DeviceToken.objects.get()
    assert device.device_name == "Samsung A23"
    assert body["token"] not in (device.digest, device.token_key)
    actions = set(AuditEvent.objects.values_list("action", flat=True))
    assert actions == {"account.created", "account.signed_in"}


@pytest.mark.django_db
def test_an_existing_account_signs_in_without_a_new_one(client, sent_codes):
    User.objects.create_user(email="owner@example.com")

    response = sign_in(client, sent_codes, "Owner@Example.com")

    assert response.status_code == 200
    assert response.json()["created"] is False
    assert User.objects.count() == 1


@pytest.mark.django_db
def test_the_token_signs_in_api_calls(client, sent_codes):
    token = sign_in(client, sent_codes).json()["token"]

    client.credentials(HTTP_AUTHORIZATION=f"Bearer {token}")

    assert client.get(ME_URL).json()["phone"] == PHONE


@pytest.mark.django_db
def test_a_wrong_code_is_refused_and_counted(client, sent_codes):
    challenge = ask_code(client).json()["challenge"]
    wrong = "000000" if sent_codes[0][1] != "000000" else "111111"

    response = client.post(SIGN_IN_URL, {"challenge": challenge, "code": wrong}, format="json")

    assert response.status_code == 400
    assert response.json()["errors"][0]["code"] == "invalid_code"
    assert SignInCode.objects.get().failed_attempts == 1
    assert not User.objects.exists()


@pytest.mark.django_db
def test_a_code_works_only_once(client, sent_codes):
    challenge = ask_code(client).json()["challenge"]
    body = {"challenge": challenge, "code": sent_codes[0][1]}

    assert client.post(SIGN_IN_URL, body, format="json").status_code == 201
    assert client.post(SIGN_IN_URL, body, format="json").status_code == 400


@pytest.mark.django_db
def test_an_expired_code_is_refused(client, sent_codes):
    challenge = ask_code(client).json()["challenge"]
    SignInCode.objects.update(expires_at=SignInCode.objects.get().created_at)

    response = client.post(
        SIGN_IN_URL, {"challenge": challenge, "code": sent_codes[0][1]}, format="json"
    )

    assert response.status_code == 400


@pytest.mark.django_db
def test_a_suspended_account_cannot_sign_in(client, sent_codes):
    User.objects.create_user(phone=PHONE, is_active=False)

    response = sign_in(client, sent_codes)

    assert response.status_code == 403
    assert response.json()["code"] == "account_suspended"
    assert not DeviceToken.objects.exists()


@pytest.mark.django_db
def test_signing_in_cancels_a_pending_deletion(client, sent_codes):
    user = User.objects.create_user(phone=PHONE)
    User.objects.filter(pk=user.pk).update(deletion_requested_at=user.created_at)

    sign_in(client, sent_codes)

    user.refresh_from_db()
    assert user.deletion_requested_at is None
    assert AuditEvent.objects.filter(action="account.deletion_cancelled").exists()


@pytest.mark.django_db
def test_codes_go_only_to_configured_countries(client, sent_codes):
    response = ask_code(client, "+15551234567")

    assert response.status_code == 400
    assert response.json()["errors"][0]["code"] == "country_not_supported"
    assert sent_codes == []
