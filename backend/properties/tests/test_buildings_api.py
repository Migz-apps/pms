import pytest
from django.db import IntegrityError, transaction
from django.urls import reverse

from audit.models import AuditEvent
from organisations.roles import Permission, role_can
from organisations.tests.conftest import assign_buildings
from properties.models import Building, Floor, Unit
from sync.models import ChangeEvent, SyncTombstone

BUILDINGS_URL = reverse("building-list")


def building_url(building):
    return reverse("building-detail", args=[building.pk])


@pytest.mark.django_db
def test_owner_adds_a_building_with_only_an_address(landlord):
    response = landlord.client.post(
        BUILDINGS_URL,
        {"name": "CHIC", "address": "CHIC building, Nyarugenge", "landmark": "Near the market"},
        format="json",
    )

    assert response.status_code == 201, response.content
    building = Building.objects.get(pk=response.json()["id"])
    assert building.organisation == landlord.organisation
    assert building.latitude is None
    assert response.json()["archived"] is False
    assert AuditEvent.objects.filter(action="building.created").count() == 1
    assert ChangeEvent.objects.get(entity="buildings").kind == ChangeEvent.Kind.CREATED


@pytest.mark.django_db
def test_coordinates_alone_are_enough_and_kept_to_six_decimals(landlord):
    response = landlord.client.post(
        BUILDINGS_URL,
        {"name": "Compound", "latitude": "-1.94418549", "longitude": "30.06190351"},
        format="json",
    )

    assert response.status_code == 201, response.content
    assert response.json()["latitude"] == "-1.944185"
    assert response.json()["longitude"] == "30.061904"


@pytest.mark.django_db
@pytest.mark.parametrize(
    ("fields", "code"),
    [
        ({"name": "Nowhere"}, "location_required"),
        ({"name": "Nowhere", "address": "   "}, "location_required"),
        ({"name": "Half", "latitude": "-1.9"}, "coordinates_incomplete"),
        ({"name": "Far", "latitude": "91", "longitude": "30"}, "max_value"),
        ({"name": "Far", "latitude": "-1.9", "longitude": "181"}, "max_value"),
    ],
)
def test_a_building_needs_a_usable_location(landlord, fields, code):
    response = landlord.client.post(BUILDINGS_URL, fields, format="json")

    assert response.status_code == 400
    assert code in {error["code"] for error in response.json()["errors"]}


@pytest.mark.django_db
def test_the_database_refuses_a_building_without_a_location(landlord):
    with pytest.raises(IntegrityError), transaction.atomic():
        Building.objects.create(organisation=landlord.organisation, name="Nowhere")


def test_only_owners_and_managers_manage_properties():
    assert role_can("owner", Permission.MANAGE_PROPERTIES)
    assert role_can("manager", Permission.MANAGE_PROPERTIES)
    assert not role_can("staff", Permission.MANAGE_PROPERTIES)


@pytest.mark.django_db
def test_staff_see_buildings_but_cannot_change_them(landlord, staff_client, make_building):
    building = make_building(landlord.organisation)
    assign_buildings(staff_client.membership, building)

    listed = staff_client.get(BUILDINGS_URL)
    created = staff_client.post(BUILDINGS_URL, {"name": "X", "address": "Y"}, format="json")
    edited = staff_client.patch(building_url(building), {"name": "Z"}, format="json")

    assert listed.status_code == 200
    assert [row["id"] for row in listed.json()["results"]] == [str(building.pk)]
    assert created.status_code == 403
    assert edited.status_code == 403
    assert created.json()["code"] == "role_not_allowed"


@pytest.mark.django_db
def test_buildings_of_other_organisations_stay_invisible(
    landlord, make_organisation, make_building
):
    other, _ = make_organisation(name="Other homes")
    hidden = make_building(other)

    assert landlord.client.get(BUILDINGS_URL).json()["results"] == []
    assert landlord.client.get(building_url(hidden)).status_code == 404


@pytest.mark.django_db
def test_archiving_hides_nothing_on_the_server_and_can_be_undone(landlord, make_building):
    building = make_building(landlord.organisation)

    archived = landlord.client.patch(building_url(building), {"archived": True}, format="json")
    building.refresh_from_db()
    archived_at = building.archived_at
    restored = landlord.client.patch(building_url(building), {"archived": False}, format="json")

    assert archived.json()["archived"] is True
    assert archived_at is not None
    assert restored.json()["archived"] is False
    actions = AuditEvent.objects.filter(action="building.updated").order_by("occurred_at")
    assert [event.changes["archived"] for event in actions] == [[False, True], [True, False]]


@pytest.mark.django_db
def test_deleting_a_building_removes_its_floors_and_units_from_phones_too(
    landlord, make_building, make_floor, make_unit
):
    building = make_building(landlord.organisation)
    floor = make_floor(building)
    unit = make_unit(building, floor=floor)

    response = landlord.client.delete(building_url(building))

    assert response.status_code == 204
    assert not Floor.objects.exists()
    assert not Unit.objects.exists()
    deleted = set(SyncTombstone.objects.values_list("entity", "record_id"))
    assert {
        ("buildings", str(building.pk)),
        ("floors", str(floor.pk)),
        ("units", str(unit.pk)),
    } <= deleted
    assert AuditEvent.objects.filter(action="building.deleted").count() == 1


@pytest.mark.django_db
def test_editing_records_only_what_changed(landlord, make_building):
    building = make_building(landlord.organisation)

    landlord.client.patch(building_url(building), {"landmark": "Blue gate"}, format="json")
    landlord.client.patch(building_url(building), {"landmark": "Blue gate"}, format="json")

    (event,) = AuditEvent.objects.filter(action="building.updated")
    assert event.changes == {"landmark": ["", "Blue gate"]}
