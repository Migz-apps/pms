"""Push delivery to the recipient's signed-in devices, with retries, and the device's push
settings."""

import datetime

import pytest
from django.core.management import call_command
from django.urls import reverse
from django.utils import timezone

from accounts.models import DeviceToken
from notifications import delivery
from notifications.kinds import Kind
from notifications.models import NotificationDelivery
from notifications.push_senders import MemorySender, Outcome
from notifications.services import notify

State = NotificationDelivery.State


def device(user, address="fid-phone-1", **fields):
    token, _ = DeviceToken.objects.create(user=user, device_name="Phone")
    settings = {"push_address": address, "notifications_on": True, "essential_on": True}
    DeviceToken.objects.filter(pk=token.pk).update(**(settings | fields))
    token.refresh_from_db()
    return token


def push_of(notification):
    return NotificationDelivery.objects.get(notification=notification, channel="push")


def send_one(user, kind=Kind.RENT_DUE):
    (notification,) = notify([user.pk], kind, {"place": "Kigali Heights · A1"})
    delivery.send_due()
    return push_of(notification)


@pytest.mark.django_db
def test_a_push_says_what_kind_of_news_never_the_details(make_user, sent_pushes):
    user = make_user(landlord=False)
    device(user)

    sent = send_one(user)

    assert sent.state == State.SENT
    ((address, message),) = sent_pushes
    assert address == "fid-phone-1"
    assert (message.title, message.channel_id) == ("Rent reminder", "reminders")
    assert message.body == "Open the app to see the details."
    assert set(message.data) == {"notification_id", "kind"}
    assert "Kigali" not in str(message)


@pytest.mark.django_db
def test_every_signed_in_device_gets_it(make_user, sent_pushes):
    user = make_user(landlord=False)
    device(user, "fid-phone-1")
    device(user, "fid-phone-2")

    send_one(user)

    assert sorted(address for address, _ in sent_pushes) == ["fid-phone-1", "fid-phone-2"]


@pytest.mark.django_db
@pytest.mark.parametrize(
    "fields",
    [{"push_address": ""}, {"notifications_on": False}, {"expiry": timezone.now()}],
    ids=["no address", "notifications off", "signed out"],
)
def test_a_device_that_cannot_show_it_is_skipped(make_user, sent_pushes, fields):
    user = make_user(landlord=False)
    device(user, **fields)

    assert send_one(user).state == State.NO_DEVICE
    assert sent_pushes == []


@pytest.mark.django_db
def test_an_address_google_no_longer_knows_is_forgotten(make_user):
    user = make_user(landlord=False)
    phone = device(user)
    MemorySender.outcomes["fid-phone-1"] = Outcome.GONE

    assert send_one(user).state == State.NO_DEVICE
    phone.refresh_from_db()
    assert phone.push_address == ""


@pytest.mark.django_db
def test_a_failed_push_is_retried_later_then_given_up(make_user):
    user = make_user(landlord=False)
    device(user)
    MemorySender.outcomes["fid-phone-1"] = Outcome.RETRY

    pending = send_one(user)
    assert (pending.state, pending.attempts) == (State.PENDING, 1)
    assert pending.next_attempt_at > timezone.now()

    for hours in range(1, delivery.MAX_ATTEMPTS + 1):
        delivery.send_due(now=timezone.now() + datetime.timedelta(hours=hours))
        pending.refresh_from_db()
    assert (pending.state, pending.attempts) == (State.FAILED, delivery.MAX_ATTEMPTS)


@pytest.mark.django_db
def test_news_older_than_a_day_is_not_pushed(make_user, sent_pushes):
    user = make_user(landlord=False)
    device(user)
    (notification,) = notify([user.pk], Kind.RENT_DUE, {})

    delivery.send_due(now=timezone.now() + datetime.timedelta(days=2))

    assert push_of(notification).state == State.EXPIRED
    assert sent_pushes == []


@pytest.mark.django_db
def test_the_push_is_in_the_recipients_language(make_user, sent_pushes):
    user = make_user(landlord=False, preferred_language="fr")
    device(user)

    send_one(user, Kind.PAYMENT_RECORDED)

    ((_, message),) = sent_pushes
    assert message.title == "Paiement enregistré"


@pytest.mark.django_db
def test_the_command_sends_what_is_due(make_user, sent_pushes, capsys):
    user = make_user(landlord=False)
    device(user)
    notify([user.pk], Kind.RENT_DUE, {})

    call_command("send_notifications")

    assert len(sent_pushes) == 1


@pytest.mark.django_db
def test_a_device_reports_its_push_settings(make_user, client_for):
    user = make_user(landlord=False)
    token, _ = DeviceToken.objects.create(user=user, device_name="Phone")
    client = client_for(user)
    client.force_authenticate(user, token=token)

    response = client.put(
        reverse("device-push"),
        {"address": "fid-phone-1", "notifications_on": True, "essential_on": False},
        format="json",
    )

    assert response.status_code == 200, response.json()
    token.refresh_from_db()
    assert (token.push_address, token.notifications_on, token.essential_on) == (
        "fid-phone-1",
        True,
        False,
    )
    assert token.push_updated_at is not None


@pytest.mark.django_db
def test_a_phone_signed_into_another_account_stops_getting_the_first_ones_pushes(
    make_user, client_for
):
    first, second = make_user(landlord=False), make_user(landlord=False)
    old = device(first, "fid-shared")
    token, _ = DeviceToken.objects.create(user=second, device_name="Phone")
    client = client_for(second)
    client.force_authenticate(second, token=token)

    client.put(
        reverse("device-push"),
        {"address": "fid-shared", "notifications_on": True, "essential_on": True},
        format="json",
    )

    old.refresh_from_db()
    assert old.push_address == ""


@pytest.mark.django_db
def test_push_settings_need_a_signed_in_device(make_user, client_for):
    response = client_for(make_user(landlord=False)).put(
        reverse("device-push"),
        {"address": "fid-phone-1", "notifications_on": True, "essential_on": True},
        format="json",
    )

    assert response.status_code == 404
