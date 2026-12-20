"""#71: what the author of a refused offline edit typed is kept (encrypted), shown to them in
their notification, and erased after 50 days or with their account."""

import datetime
import uuid

import pytest
from django.core.management import call_command
from django.db import connection
from django.urls import reverse
from django.utils import timezone

from accounts import deletion
from notifications.kinds import Kind
from organisations.models import Organisation
from sync.models import RefusedChange

PUSH, PULL = reverse("sync-push"), reverse("sync-pull")
PHONE_NOW = 1_600_000_000_000
HOUR = 60 * 60 * 1000


@pytest.fixture
def refused(make_organisation, client_for):
    """An offline rename made an hour before someone renamed the organisation online."""
    organisation, owner = make_organisation()
    Organisation.objects.filter(pk=organisation.pk).update(
        created_at=timezone.now() - datetime.timedelta(hours=3)
    )
    organisation.refresh_from_db()
    organisation.name = "Renamed online"
    organisation.save()
    mutation = {
        "id": str(uuid.uuid4()),
        "entity": "organisations",
        "op": "update",
        "record_id": str(organisation.pk),
        "edited_at": PHONE_NOW - HOUR,
        "fields": {"name": {"value": "Typed offline", "base": "Kigali Homes"}},
    }
    client = client_for(owner)
    response = client.post(PUSH, {"sent_at": PHONE_NOW, "mutations": [mutation]}, format="json")
    assert response.json()["results"][0]["refused_fields"] == ["name"]
    return owner, client


def notification_of(client):
    rows = client.get(PULL, {"cursor": "0"}).json()["changes"]["notifications"]
    (row,) = [row for row in rows if row["kind"] == Kind.CHANGE_REFUSED]
    return row


@pytest.mark.django_db
def test_the_author_sees_what_was_not_saved(refused):
    _, client = refused

    row = notification_of(client)

    assert row["values"] == {
        "entity": "organisations",
        "label": "Renamed online",
        "fields": ["name"],
    }
    assert row["refused"] == {
        "typed": {"name": "Typed offline"},
        "server": {"name": "Renamed online"},
    }
    assert row["target_entity"] == "organisations"


@pytest.mark.django_db
def test_the_values_are_stored_encrypted(refused):
    with connection.cursor() as cursor:
        cursor.execute("SELECT values_text FROM sync_refusedchange")
        (stored,) = cursor.fetchone()

    assert "Typed offline" not in stored
    assert RefusedChange.objects.get().values == {"name": "Typed offline"}


@pytest.mark.django_db
def test_the_values_are_erased_after_fifty_days(refused):
    _, client = refused
    RefusedChange.objects.update(created_at=timezone.now() - datetime.timedelta(days=51))

    call_command("purge_idempotency_keys")

    assert not RefusedChange.objects.exists()
    assert notification_of(client)["refused"] is None


@pytest.mark.django_db
def test_the_values_are_erased_with_the_account(refused, make_organisation, add_member):
    owner, _ = refused
    # An organisation left with no other member is closed, so erasure can go ahead.
    assert deletion.complete_deletion(owner)

    assert not RefusedChange.objects.exists()
