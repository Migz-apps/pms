"""The inbox on phones through sync: each person's own notifications, read state, delivery
confirmed by the next pull, the 12-month purge and erasure with the account."""

import datetime
import uuid

import pytest
from django.core.management import call_command
from django.urls import reverse
from django.utils import timezone

from accounts import deletion
from notifications.kinds import Kind
from notifications.models import Notification, NotificationDelivery
from notifications.services import notify

PULL, PUSH = reverse("sync-pull"), reverse("sync-push")
PHONE_NOW = 1_600_000_000_000


def pull(client, cursor="0"):
    response = client.get(PULL, {"cursor": cursor})
    assert response.status_code == 200, response.content
    return response.json()


def mark_read(client, notification_id, value):
    mutation = {
        "id": str(uuid.uuid4()),
        "entity": "notifications",
        "op": "update",
        "record_id": str(notification_id),
        "edited_at": PHONE_NOW,
        "fields": {"read_at": {"value": value, "base": None}},
    }
    response = client.post(PUSH, {"sent_at": PHONE_NOW, "mutations": [mutation]}, format="json")
    assert response.status_code == 200, response.content
    return response.json()["results"][0]


@pytest.mark.django_db
def test_a_person_receives_only_their_own_notifications(make_user, client_for):
    mine, theirs = make_user(landlord=False), make_user(landlord=False)
    (note,) = notify([mine.pk], Kind.RENT_DUE, {"place": "Kigali Heights · A1"})
    notify([theirs.pk], Kind.RENT_DUE, {})

    received = pull(client_for(mine))["changes"]["notifications"]

    assert [row["id"] for row in received] == [str(note.pk)]
    assert received[0]["category"] == "reminders"
    assert received[0]["values"] == {"place": "Kigali Heights · A1"}
    assert received[0]["read_at"] is None


@pytest.mark.django_db
def test_the_next_pull_confirms_the_inbox_was_delivered(make_user, client_for):
    user = make_user(landlord=False)
    (note,) = notify([user.pk], Kind.RENT_DUE, {})
    client = client_for(user)
    inbox = NotificationDelivery.objects.get(notification=note, channel="inbox")

    pull(client)
    inbox.refresh_from_db()
    assert inbox.state == "pending"

    # Tests run in one transaction, so a cursor never passes their own writes; a phone's
    # next cursor is past everything its previous pull returned.
    note.refresh_from_db()
    pull(client, str(note.sync_version + 1))
    inbox.refresh_from_db()
    assert (inbox.state, inbox.done_at is not None) == ("delivered", True)


@pytest.mark.django_db
def test_read_on_one_phone_is_read_everywhere_and_stays_read(make_user, client_for):
    user = make_user(landlord=False)
    (note,) = notify([user.pk], Kind.RENT_DUE, {})
    client = client_for(user)

    result = mark_read(client, note.pk, "2026-12-19T08:00:00Z")
    assert result["record"]["read_at"] is not None
    mark_read(client, note.pk, None)

    note.refresh_from_db()
    assert note.read_at is not None


@pytest.mark.django_db
def test_nobody_can_mark_someone_elses_notification(make_user, client_for):
    mine, theirs = make_user(landlord=False), make_user(landlord=False)
    (note,) = notify([theirs.pk], Kind.RENT_DUE, {})

    result = mark_read(client_for(mine), note.pk, "2026-12-19T08:00:00Z")

    assert result["status"] == "rejected"
    note.refresh_from_db()
    assert note.read_at is None


@pytest.mark.django_db
def test_notifications_older_than_a_year_leave_their_owners_phones_only(make_user, client_for):
    mine, theirs = make_user(landlord=False), make_user(landlord=False)
    (old,) = notify([mine.pk], Kind.RENT_DUE, {})
    notify([theirs.pk], Kind.RENT_DUE, {})
    cursors = {user: pull(client_for(user))["cursor"] for user in (mine, theirs)}
    Notification.objects.filter(pk=old.pk).update(
        created_at=timezone.now() - datetime.timedelta(days=366)
    )

    call_command("purge_notifications")

    assert not Notification.objects.filter(pk=old.pk).exists()
    assert pull(client_for(mine), cursors[mine])["deleted"]["notifications"] == [str(old.pk)]
    assert pull(client_for(theirs), cursors[theirs])["deleted"]["notifications"] == []


@pytest.mark.django_db
def test_erasing_an_account_erases_its_inbox(renter, landlord, billed_lease):
    assert Notification.objects.filter(recipient=renter).exists()

    assert deletion.complete_deletion(renter)

    assert not Notification.objects.filter(recipient=renter).exists()
