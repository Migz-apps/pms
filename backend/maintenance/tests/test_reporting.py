"""Reporting a problem: members for any unit or a building's common areas (staff in the
buildings they work in), tenants for the unit of a running lease."""

import pytest
from django.urls import reverse

from audit.models import AuditEvent
from maintenance.models import RepairRequest, RepairUpdate, Status
from maintenance.tests.conftest import REPORT
from organisations.tests.conftest import assign_buildings

REPAIRS = reverse("repair-list")


def problem(**fields):
    return {"category": "electricity", "description": "No power in the hall.", **fields}


@pytest.mark.django_db
def test_a_member_reports_a_common_area_problem(landlord, make_building):
    building = make_building(landlord.organisation)

    response = landlord.client.post(REPAIRS, problem(building=str(building.pk)), format="json")

    assert response.status_code == 201, response.json()
    repair = RepairRequest.objects.get(pk=response.json()["id"])
    assert repair.unit is None
    assert repair.lease is None
    assert repair.status == Status.REPORTED
    assert repair.reported_by == landlord.owner
    assert list(repair.updates.values_list("kind", flat=True)) == [RepairUpdate.Kind.REPORTED]
    assert AuditEvent.objects.filter(action="repair.reported", target_id=str(repair.pk)).exists()


@pytest.mark.django_db
def test_a_problem_in_a_let_unit_follows_its_running_lease(landlord, unit, lease):
    body = problem(building=str(unit.building_id), unit=str(unit.pk))

    response = landlord.client.post(REPAIRS, body, format="json")

    assert response.status_code == 201, response.json()
    assert response.json()["lease"] == str(lease.pk)


@pytest.mark.django_db
def test_staff_report_problems_too(landlord, unit, staff, client_for):
    assign_buildings(staff.memberships.get(), unit.building)
    body = problem(building=str(unit.building_id), unit=str(unit.pk))

    response = client_for(staff, landlord.organisation).post(REPAIRS, body, format="json")

    assert response.status_code == 201, response.json()


@pytest.mark.django_db
def test_the_unit_must_be_in_the_building(landlord, unit, make_building):
    other = make_building(landlord.organisation, name="Other block")
    body = problem(building=str(other.pk), unit=str(unit.pk))

    response = landlord.client.post(REPAIRS, body, format="json")

    assert response.status_code == 400
    assert response.json()["errors"][0]["code"] == "unit_not_in_building"


@pytest.mark.django_db
def test_an_archived_place_takes_no_new_problems(landlord, unit):
    unit.archived_at = unit.created_at
    unit.save()
    body = problem(building=str(unit.building_id), unit=str(unit.pk))

    response = landlord.client.post(REPAIRS, body, format="json")

    assert response.status_code == 400


@pytest.mark.django_db
def test_a_tenant_reports_a_problem_in_their_unit(repair, renter, lease):
    assert repair.lease == lease
    assert repair.unit == lease.unit
    assert repair.building == lease.unit.building
    assert repair.reported_by == renter
    assert repair.organisation == lease.organisation


@pytest.mark.django_db
def test_a_tenant_reports_only_for_their_own_running_lease(
    renter, lease, make_tenant, make_lease, make_unit, client_for
):
    someone = make_tenant(lease.organisation, full_name="Eric")
    other_lease = make_lease(make_unit(lease.unit.building, name="B1"), someone)
    ended = make_lease(make_unit(lease.unit.building, name="C1"), lease.tenant)
    ended.ended_on = ended.start_date
    ended.save()
    client = client_for(renter)

    for refused in (other_lease, ended):
        body = problem(lease=str(refused.pk))
        assert client.post(REPORT, body, format="json").status_code == 400

    assert client.post(REPORT, problem(lease=str(lease.pk)), format="json").status_code == 201


@pytest.mark.django_db
def test_people_with_no_tie_to_the_landlord_cannot_report(make_user, lease, client_for):
    stranger = client_for(make_user(landlord=False))

    response = stranger.post(REPORT, problem(lease=str(lease.pk)), format="json")

    assert response.status_code == 400
    assert not RepairRequest.objects.exists()
