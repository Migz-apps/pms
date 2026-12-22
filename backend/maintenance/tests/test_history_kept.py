"""A place or lease with repairs keeps them: it is archived or ended, never deleted."""

import pytest
from django.urls import reverse

from maintenance.models import RepairRequest


@pytest.fixture
def vacant_unit_repair(landlord, make_building, make_unit):
    """A problem found in a unit nobody rents."""
    unit = make_unit(make_building(landlord.organisation, name="Block C"), name="C1")
    body = {
        "building": str(unit.building_id),
        "unit": str(unit.pk),
        "category": "structure",
        "description": "Cracked wall",
    }
    response = landlord.client.post(reverse("repair-list"), body, format="json")
    return RepairRequest.objects.get(pk=response.json()["id"])


@pytest.mark.django_db
@pytest.mark.parametrize(
    ("name", "place"),
    [("unit-detail", lambda repair: repair.unit), ("building-detail", lambda r: r.building)],
)
def test_a_place_with_repairs_is_not_deleted(landlord, vacant_unit_repair, name, place):
    response = landlord.client.delete(reverse(name, args=[place(vacant_unit_repair).pk]))

    assert response.status_code == 400
    assert response.json()["errors"][0]["code"] == "has_repairs"
    assert RepairRequest.objects.filter(pk=vacant_unit_repair.pk).exists()


@pytest.mark.django_db
def test_a_lease_with_repairs_is_not_deleted(landlord, repair):
    response = landlord.client.delete(reverse("lease-detail", args=[repair.lease_id]))

    assert response.status_code == 400
    assert response.json()["errors"][0]["code"] == "has_history"
