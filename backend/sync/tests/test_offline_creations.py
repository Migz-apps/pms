import time
import uuid

import pytest

from organisations.models import Membership, Organisation
from sync.tests.test_push import MINUTE, change, push


def now_ms():
    return int(time.time() * 1000)


def create_offline(minutes_ago):
    return change(
        "organisations",
        "create",
        uuid.uuid4(),
        fields={"name": {"value": "Offline flats"}, "country": {"value": "RW"}},
        minutes_ago=minutes_ago,
    )


def rename(record_id, value, *, minutes_ago, base="Offline flats"):
    return change(
        "organisations",
        "update",
        record_id,
        fields={"name": {"value": value, "base": base}},
        minutes_ago=minutes_ago,
    )


@pytest.mark.django_db
def test_an_edit_made_before_the_first_sync_is_kept(make_user, client_for):
    create = create_offline(minutes_ago=20)

    created, renamed = push(
        client_for(make_user()), create, rename(create["record_id"], "Renamed", minutes_ago=10)
    )

    assert renamed["status"] == "applied", renamed
    assert renamed["refused_fields"] == []
    assert Organisation.objects.get(pk=created["record_id"]).name == "Renamed"


@pytest.mark.django_db
def test_an_edit_sent_in_a_later_batch_is_kept(make_user, client_for):
    """A long offline queue is sent in several batches."""
    client = client_for(make_user())
    (created,) = push(client, create_offline(minutes_ago=20))

    (renamed,) = push(client, rename(created["record_id"], "Renamed", minutes_ago=10))

    assert renamed["status"] == "applied", renamed
    assert Organisation.objects.get(pk=created["record_id"]).name == "Renamed"


@pytest.mark.django_db
def test_an_online_change_after_the_offline_creation_still_beats_an_older_edit(
    make_user, client_for
):
    client = client_for(make_user())
    (created,) = push(client, create_offline(minutes_ago=30))
    organisation = Organisation.objects.get(pk=created["record_id"])
    organisation.name = "Renamed online just now"
    organisation.save()

    (renamed,) = push(client, rename(organisation.pk, "Offline", minutes_ago=10))

    assert renamed["status"] == "conflict"
    assert renamed["refused_fields"] == ["name"]
    organisation.refresh_from_db()
    assert organisation.name == "Renamed online just now"


@pytest.mark.django_db
def test_every_field_of_a_record_created_offline_dates_from_its_creation(make_user, client_for):
    (created,) = push(client_for(make_user()), create_offline(minutes_ago=10))

    organisation = Organisation.objects.get(pk=created["record_id"])
    times = organisation.field_changed_at
    assert {"name", "country_id"} <= set(times)
    assert len(set(times.values())) == 1
    assert abs(times["name"] - (now_ms() - 10 * MINUTE)) < 5_000
    # Rows written by the same creation, such as the owner's membership, share its time.
    owner = Membership.objects.get(organisation=organisation)
    assert set(owner.field_changed_at.values()) == {times["name"]}


@pytest.mark.django_db
def test_doubtful_timing_on_a_creation_falls_back_to_the_start_value_rule(make_user, client_for):
    client = client_for(make_user())
    # Edited "after" it was sent: the phone's clock was changed in between.
    (created,) = push(client, create_offline(minutes_ago=-30))
    organisation = Organisation.objects.get(pk=created["record_id"])
    assert organisation.field_changed_at == {}

    (renamed,) = push(client, rename(organisation.pk, "Renamed", minutes_ago=-20))

    assert renamed["status"] == "applied", renamed
    organisation.refresh_from_db()
    assert organisation.name == "Renamed"
