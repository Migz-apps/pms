import pytest
from django.urls import reverse

from properties.models import Unit

UNITS_URL = reverse("unit-list")
FLOORS_URL = reverse("floor-list")


def error_codes(response):
    return {(error["field"], error["code"]) for error in response.json()["errors"]}


@pytest.mark.django_db
def test_an_apartment_keeps_its_rooms_and_is_residential(landlord, make_building):
    building = make_building(landlord.organisation)

    response = landlord.client.post(
        UNITS_URL,
        {
            "building": str(building.pk),
            "name": "A1",
            "unit_type": "apartment",
            "bedrooms": 2,
            "bathrooms": 1,
            "furnished": True,
            "size_m2": "64.5",
        },
        format="json",
    )

    assert response.status_code == 201, response.content
    body = response.json()
    assert body["category"] == "residential"
    assert (body["bedrooms"], body["bathrooms"], body["furnished"]) == (2, 1, True)
    assert body["size_m2"] == "64.50"


@pytest.mark.django_db
@pytest.mark.parametrize("unit_type", ["office", "warehouse"])
def test_commercial_space_let_by_size_needs_its_size(landlord, make_building, unit_type):
    building = make_building(landlord.organisation)

    response = landlord.client.post(
        UNITS_URL,
        {"building": str(building.pk), "name": "B2", "unit_type": unit_type},
        format="json",
    )

    assert response.status_code == 400
    assert ("size_m2", "required_for_unit_type") in error_codes(response)


@pytest.mark.django_db
def test_fields_of_other_types_are_left_empty(landlord, make_building):
    building = make_building(landlord.organisation)

    response = landlord.client.post(
        UNITS_URL,
        {
            "building": str(building.pk),
            "name": "Shop 2",
            "unit_type": "shop",
            "bedrooms": 3,
            "street_facing": True,
        },
        format="json",
    )

    assert response.status_code == 201, response.content
    assert response.json()["bedrooms"] is None
    assert response.json()["street_facing"] is True
    assert response.json()["category"] == "commercial"


@pytest.mark.django_db
def test_changing_the_type_clears_fields_the_new_type_does_not_have(
    landlord, make_building, make_unit
):
    unit = make_unit(make_building(landlord.organisation), bedrooms=2, furnished=True)

    response = landlord.client.patch(
        reverse("unit-detail", args=[unit.pk]),
        {"unit_type": "parking_space", "covered": True},
        format="json",
    )

    assert response.status_code == 200, response.content
    unit.refresh_from_db()
    assert (unit.bedrooms, unit.furnished, unit.covered) == (None, None, True)


@pytest.mark.django_db
def test_unit_names_are_unique_within_a_building_only(landlord, make_building, make_unit):
    first = make_building(landlord.organisation, name="First")
    second = make_building(landlord.organisation, name="Second")
    make_unit(first, name="A1")

    same_building = landlord.client.post(
        UNITS_URL,
        {"building": str(first.pk), "name": "A1", "unit_type": "room"},
        format="json",
    )
    other_building = landlord.client.post(
        UNITS_URL,
        {"building": str(second.pk), "name": "A1", "unit_type": "room"},
        format="json",
    )

    assert ("name", "unit_name_taken") in error_codes(same_building)
    assert other_building.status_code == 201


@pytest.mark.django_db
def test_a_unit_cannot_use_a_floor_of_another_building(landlord, make_building, make_floor):
    building = make_building(landlord.organisation, name="First")
    elsewhere = make_floor(make_building(landlord.organisation, name="Second"))

    response = landlord.client.post(
        UNITS_URL,
        {
            "building": str(building.pk),
            "floor": str(elsewhere.pk),
            "name": "A",
            "unit_type": "room",
        },
        format="json",
    )

    assert ("floor", "floor_not_in_building") in error_codes(response)


@pytest.mark.django_db
def test_records_of_other_organisations_cannot_be_linked(
    landlord, make_organisation, make_building
):
    foreign = make_building(make_organisation(name="Other")[0])

    response = landlord.client.post(
        UNITS_URL,
        {"building": str(foreign.pk), "name": "A1", "unit_type": "room"},
        format="json",
    )

    assert ("building", "does_not_exist") in error_codes(response)


@pytest.mark.django_db
def test_units_can_be_listed_per_building(landlord, make_building, make_unit):
    first = make_building(landlord.organisation, name="First")
    make_unit(first, name="A1")
    make_unit(make_building(landlord.organisation, name="Second"), name="B1")

    response = landlord.client.get(UNITS_URL, {"building": str(first.pk)})

    assert [row["name"] for row in response.json()["results"]] == ["A1"]


@pytest.mark.django_db
def test_a_building_has_one_floor_per_level(landlord, make_building, make_floor):
    building = make_building(landlord.organisation)
    make_floor(building, level=0)

    taken = landlord.client.post(
        FLOORS_URL,
        {"building": str(building.pk), "name": "Ground", "level": 0},
        format="json",
    )
    basement = landlord.client.post(
        FLOORS_URL,
        {"building": str(building.pk), "name": "Basement", "level": -1},
        format="json",
    )

    assert ("level", "floor_level_taken") in error_codes(taken)
    assert basement.status_code == 201, basement.content


@pytest.mark.django_db
def test_deleting_a_floor_keeps_its_units(landlord, make_building, make_floor, make_unit):
    building = make_building(landlord.organisation)
    floor = make_floor(building)
    unit = make_unit(building, floor=floor)

    response = landlord.client.delete(reverse("floor-detail", args=[floor.pk]))

    assert response.status_code == 204
    unit.refresh_from_db()
    assert unit.floor is None
    assert Unit.objects.count() == 1


@pytest.mark.django_db
def test_a_unit_cannot_move_to_another_building(landlord, make_building, make_unit):
    unit = make_unit(make_building(landlord.organisation, name="First"))
    other = make_building(landlord.organisation, name="Second")

    landlord.client.patch(
        reverse("unit-detail", args=[unit.pk]), {"building": str(other.pk)}, format="json"
    )

    unit.refresh_from_db()
    assert unit.building.name == "First"
