import pytest
from django.core.exceptions import ImproperlyConfigured
from django.urls import reverse
from rest_framework.test import APIClient

from accounts.models import DeviceToken, User
from accounts.senders import check_production_sender, masked
from audit.models import AuditEvent

PHONE = "+250788123456"


@pytest.fixture
def account():
    return User.objects.create_user(phone=PHONE, full_name="Aline")


def device_client(user, name="Phone"):
    _device, token = DeviceToken.objects.create(user=user, device_name=name)
    client = APIClient()
    client.credentials(HTTP_AUTHORIZATION=f"Bearer {token}")
    return client


@pytest.mark.django_db
def test_devices_are_listed_with_the_current_one_marked(account):
    phone = device_client(account, "Samsung A23")
    device_client(account, "Tablet")

    devices = phone.get(reverse("device-list")).json()

    assert {d["device_name"]: d["current"] for d in devices} == {
        "Samsung A23": True,
        "Tablet": False,
    }
    assert all(d["last_active_at"] for d in devices)


@pytest.mark.django_db
def test_another_device_can_be_signed_out(account):
    phone = device_client(account)
    tablet = device_client(account, "Tablet")
    tablet_id = DeviceToken.objects.get(device_name="Tablet").device_id

    response = phone.delete(reverse("device-detail", args=[tablet_id]))

    assert response.status_code == 204
    assert tablet.get(reverse("me")).status_code == 401
    assert AuditEvent.objects.filter(action="account.device_signed_out").exists()


@pytest.mark.django_db
def test_someone_elses_device_is_not_found(account):
    other = User.objects.create_user(phone="+250722654321")
    device_client(other)
    other_device = DeviceToken.objects.get(user=other).device_id

    response = device_client(account).delete(reverse("device-detail", args=[other_device]))

    assert response.status_code == 404


@pytest.mark.django_db
def test_signing_out_ends_this_device_only(account):
    phone = device_client(account)
    tablet = device_client(account, "Tablet")

    assert phone.post(reverse("auth-sign-out")).status_code == 204

    assert phone.get(reverse("me")).status_code == 401
    assert tablet.get(reverse("me")).status_code == 200


@pytest.mark.django_db
def test_name_and_language_can_be_changed_but_not_contacts(account):
    client = device_client(account)

    response = client.patch(
        reverse("me"),
        {"full_name": "Aline Uwase", "preferred_language": "fr", "phone": "+250722000000"},
        format="json",
    )

    assert response.status_code == 200
    account.refresh_from_db()
    assert (account.full_name, account.preferred_language, account.phone) == (
        "Aline Uwase",
        "fr",
        PHONE,
    )
    event = AuditEvent.objects.get(action="account.profile_updated")
    assert event.changes == {"full_name": ["hidden", "hidden"], "preferred_language": ["en", "fr"]}


@pytest.mark.django_db
def test_a_new_email_needs_its_code(account, sent_codes):
    client = device_client(account)
    challenge = client.post(
        reverse("me-contact-code"), {"identifier": "aline@example.com"}, format="json"
    ).json()["challenge"]

    response = client.post(
        reverse("me-contact"), {"challenge": challenge, "code": sent_codes[0][1]}, format="json"
    )

    assert response.status_code == 200
    assert response.json()["email"] == "aline@example.com"
    assert User.objects.get_by_phone_or_email("aline@example.com") == account


@pytest.mark.django_db
def test_a_contact_used_by_another_account_is_refused(account, sent_codes):
    User.objects.create_user(email="taken@example.com")
    client = device_client(account)
    challenge = client.post(
        reverse("me-contact-code"), {"identifier": "taken@example.com"}, format="json"
    ).json()["challenge"]

    response = client.post(
        reverse("me-contact"), {"challenge": challenge, "code": sent_codes[0][1]}, format="json"
    )

    assert response.status_code == 400
    assert response.json()["errors"][0]["code"] == "contact_in_use"


@pytest.mark.django_db
def test_a_sign_in_code_cannot_change_a_contact(account, sent_codes):
    challenge = (
        APIClient().post(reverse("auth-code"), {"identifier": PHONE}, format="json").json()
    )["challenge"]

    response = device_client(account).post(
        reverse("me-contact"), {"challenge": challenge, "code": sent_codes[0][1]}, format="json"
    )

    assert response.status_code == 400


def test_production_refuses_senders_that_only_log(settings):
    settings.DEBUG = False
    settings.SIGN_IN_CODE_SENDER = "log"

    with pytest.raises(ImproperlyConfigured):
        check_production_sender()


def test_logs_show_only_part_of_a_phone_or_email():
    assert masked(PHONE) == "+250******456"
    assert masked("owner@example.com") == "o***@example.com"
