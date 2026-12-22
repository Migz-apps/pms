"""What tenants see of their repairs: their own only, and never the worker's phone number."""

import pytest
from django.urls import reverse

from maintenance.tests.conftest import REPORT, act

MY_REPAIRS = reverse("my-repair-list")


@pytest.mark.django_db
def test_the_list_needs_the_landlord(repair, renter, client_for):
    assert client_for(renter).get(MY_REPAIRS).status_code == 400


@pytest.mark.django_db
def test_a_tenant_follows_their_repair_without_the_workers_phone(
    landlord, repair, renter, client_for
):
    act(landlord.client, repair, "assigned", worker_name="Claude", worker_phone="0788123456")

    response = client_for(renter).get(MY_REPAIRS, {"organisation": str(landlord.organisation.pk)})

    assert response.status_code == 200
    (item,) = response.json()["results"]
    assert item["status"] == "assigned"
    assert item["assignee_name"] == "Claude"
    assert item["place"] == "Kigali Heights · A1"
    assert [update["kind"] for update in item["updates"]] == ["reported", "assigned"]
    assert item["updates"][0]["mine"] is True
    assert "0788123456" not in response.content.decode()
    assert "+250788123456" not in response.content.decode()


@pytest.mark.django_db
def test_a_tenant_sees_the_repairs_logged_for_their_lease_but_not_common_areas(
    landlord, unit, lease, renter, client_for
):
    repairs = reverse("repair-list")
    common = {"building": str(unit.building_id), "category": "security", "description": "Gate"}
    in_unit = {**common, "unit": str(unit.pk), "description": "Window"}
    landlord.client.post(repairs, common, format="json")
    landlord.client.post(repairs, in_unit, format="json")

    response = client_for(renter).get(MY_REPAIRS, {"organisation": str(landlord.organisation.pk)})

    assert [item["description"] for item in response.json()["results"]] == ["Window"]


@pytest.mark.django_db
def test_other_tenants_never_see_or_touch_a_repair(
    repair, make_user, make_tenant, make_lease, make_unit, client_for, lease
):
    neighbour = make_user(landlord=False)
    make_tenant(lease.organisation, full_name="Eric", user=neighbour)
    client = client_for(neighbour)

    assert client.get(reverse("my-repair-detail", args=[repair.pk])).status_code == 404
    response = client.post(
        reverse("my-repair-update-list"),
        {"repair": str(repair.pk), "kind": "note", "note": "Hello"},
        format="json",
    )
    assert response.status_code == 400


@pytest.mark.django_db
def test_tenants_cannot_take_the_landlords_actions(repair, renter, client_for):
    client = client_for(renter)
    body = {"repair": str(repair.pk), "kind": "done"}

    response = client.post(reverse("my-repair-update-list"), body, format="json")

    assert response.status_code == 400


@pytest.mark.django_db
def test_a_tenant_without_a_running_lease_cannot_report(renter, lease, client_for):
    lease.ended_on = lease.start_date
    lease.save()

    body = {"lease": str(lease.pk), "category": "water", "description": "Leak"}
    response = client_for(renter).post(REPORT, body, format="json")

    assert response.status_code == 400
