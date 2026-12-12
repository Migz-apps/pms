import uuid
from datetime import timedelta

import pytest
from django.urls import reverse
from django.utils import timezone

from organisations.models import Role
from properties.models import Building, PropertyPhoto, Unit
from sync.models import SyncTombstone
from sync.tests.test_push import change, push

PULL_URL = reverse("sync-pull")


def new_building(organisation, name="Offline block"):
    return change(
        "buildings",
        "create",
        uuid.uuid4(),
        fields={"name": {"value": name}, "address": {"value": "KN 3 Rd"}},
        organisation=organisation.pk,
    )


@pytest.mark.django_db
def test_a_building_its_floor_and_unit_created_offline_together(landlord):
    building = new_building(landlord.organisation)
    floor = change(
        "floors",
        "create",
        uuid.uuid4(),
        fields={
            "building": {"value": building["record_id"]},
            "name": {"value": "First floor"},
            "level": {"value": 1},
        },
        organisation=landlord.organisation.pk,
    )
    unit = change(
        "units",
        "create",
        uuid.uuid4(),
        fields={
            "building": {"value": building["record_id"]},
            "floor": {"value": floor["record_id"]},
            "name": {"value": "1A"},
            "unit_type": {"value": "apartment"},
            "bedrooms": {"value": 2},
        },
        organisation=landlord.organisation.pk,
    )

    results = push(landlord.client, building, floor, unit)

    assert [result["status"] for result in results] == ["applied"] * 3, results
    created = Unit.objects.get(pk=results[2]["record_id"])
    assert str(created.building_id) == results[0]["record_id"]
    assert str(created.floor_id) == results[1]["record_id"]
    assert results[2]["record"]["category"] == "residential"


@pytest.mark.django_db
def test_staff_changes_made_offline_are_refused(landlord, add_member, client_for):
    staff = add_member(landlord.organisation, Role.STAFF).user

    (result,) = push(client_for(staff), new_building(landlord.organisation))

    assert result["status"] == "rejected"
    assert result["error"]["code"] == "role_not_allowed"
    assert not Building.objects.exists()


@pytest.mark.django_db
def test_offline_edits_go_through_the_same_unit_rules(landlord, make_building, make_unit):
    unit = make_unit(make_building(landlord.organisation), bedrooms=3)
    # Created well before the offline edit, so the edit is clearly the newer one.
    Unit.objects.filter(pk=unit.pk).update(created_at=timezone.now() - timedelta(hours=3))

    (result,) = push(
        landlord.client,
        change(
            "units",
            "update",
            unit.pk,
            fields={"unit_type": {"value": "office", "base": "apartment"}},
            # Made after the unit was created, so it is the newer edit.
            minutes_ago=0,
        ),
    )

    assert result["status"] == "rejected"
    assert result["error"]["errors"][0]["code"] == "required_for_unit_type"
    # The phone gets the server's version back, to undo its local edit.
    assert result["record"]["unit_type"] == "apartment"


@pytest.mark.django_db
def test_archiving_offline_applies_only_to_the_state_the_phone_saw(landlord, make_building):
    building = make_building(landlord.organisation)

    stale = push(
        landlord.client,
        change(
            "buildings", "update", building.pk, fields={"archived": {"value": True, "base": True}}
        ),
    )
    current = push(
        landlord.client,
        change(
            "buildings", "update", building.pk, fields={"archived": {"value": True, "base": False}}
        ),
    )

    assert stale[0]["status"] == "conflict"
    assert current[0]["status"] == "applied"
    building.refresh_from_db()
    assert building.archived_at is not None


@pytest.mark.django_db
def test_a_unit_deleted_offline_disappears_from_other_phones(landlord, make_building, make_unit):
    unit = make_unit(make_building(landlord.organisation))

    (result,) = push(landlord.client, change("units", "delete", unit.pk))

    assert result["deleted"] is True
    assert SyncTombstone.objects.filter(entity="units", record_id=str(unit.pk)).exists()


@pytest.mark.django_db
def test_photos_cannot_be_changed_offline(landlord, make_building):
    building = make_building(landlord.organisation)

    (result,) = push(
        landlord.client,
        change(
            "property_photos",
            "create",
            uuid.uuid4(),
            fields={"building": {"value": str(building.pk)}},
            organisation=landlord.organisation.pk,
        ),
    )

    assert result["status"] == "rejected"
    assert result["error"]["errors"][0]["code"] == "field_not_syncable"
    assert not PropertyPhoto.objects.exists()


@pytest.mark.django_db
def test_phones_receive_only_their_organisations_properties(
    landlord, make_organisation, make_building, make_unit, make_floor, client_for
):
    mine = make_building(landlord.organisation)
    make_floor(mine)
    make_unit(mine)
    other, stranger = make_organisation(name="Other")
    make_building(other, name="Not mine")

    changes = landlord.client.get(PULL_URL, {"cursor": "0"}).json()["changes"]

    assert [row["name"] for row in changes["buildings"]] == [mine.name]
    assert len(changes["floors"]) == 1
    assert len(changes["units"]) == 1
    assert changes["property_photos"] == []
    assert client_for(stranger).get(PULL_URL, {"cursor": "0"}).json()["changes"]["units"] == []
