"""Staff see and report in the buildings they work in, and keep the repairs involving them."""

import pytest
from django.urls import reverse

from maintenance.models import RepairRequest
from organisations.tests.conftest import assign_buildings

REPAIRS = reverse("repair-list")
PULL = reverse("sync-pull")


def problem(building, unit):
    return {
        "category": "water",
        "description": "The tap leaks.",
        "building": str(building.pk),
        "unit": str(unit.pk),
    }


@pytest.fixture
def two_buildings(landlord, make_building, make_unit, make_tenant, make_lease, staff):
    """Two buildings, each with a let unit and a reported repair; the staff member works in
    the first."""
    places = []
    for name in ("First", "Second"):
        building = make_building(landlord.organisation, name=name)
        unit = make_unit(building, name=f"{name} A1")
        make_lease(unit, make_tenant(landlord.organisation, full_name=f"{name} tenant"))
        landlord.client.post(REPAIRS, problem(building, unit), format="json")
        places.append((building, unit))
    assign_buildings(staff.memberships.get(), places[0][0])
    return places


def names(rows, field="name"):
    return sorted(row[field] for row in rows)


@pytest.mark.django_db
def test_staff_phones_get_only_their_buildings(landlord, two_buildings, staff, client_for):
    changes = client_for(staff).get(PULL, {"cursor": "0"}).json()["changes"]

    assert names(changes["buildings"]) == ["First"]
    assert names(changes["units"]) == ["First A1"]
    assert names(changes["tenants"], "full_name") == ["First tenant"]
    (repair,) = changes["repair_requests"]
    assert repair["building"] == str(two_buildings[0][0].pk)
    (assignment,) = changes["building_assignments"]
    assert assignment["building"] == str(two_buildings[0][0].pk)


@pytest.mark.django_db
def test_owners_still_get_everything(landlord, two_buildings, staff):
    changes = landlord.client.get(PULL, {"cursor": "0"}).json()["changes"]

    assert names(changes["buildings"]) == ["First", "Second"]
    assert len(changes["repair_requests"]) == 2
    assert len(changes["building_assignments"]) == 1


@pytest.mark.django_db
def test_a_repair_given_to_them_elsewhere_stays_visible(landlord, two_buildings, staff, client_for):
    second, _ = two_buildings[1]
    RepairRequest.objects.filter(building=second).update(assignee=staff)

    changes = client_for(staff).get(PULL, {"cursor": "0"}).json()["changes"]
    listed = client_for(staff, landlord.organisation).get(REPAIRS).json()["results"]

    assert len(changes["repair_requests"]) == 2
    assert len(listed) == 2


@pytest.mark.django_db
def test_staff_report_only_in_their_buildings(landlord, two_buildings, staff, client_for):
    client = client_for(staff, landlord.organisation)

    elsewhere = client.post(REPAIRS, problem(*two_buildings[1]), format="json")
    theirs = client.post(REPAIRS, problem(*two_buildings[0]), format="json")

    assert elsewhere.status_code == 403
    assert elsewhere.json()["code"] == "not_your_building"
    assert theirs.status_code == 201
