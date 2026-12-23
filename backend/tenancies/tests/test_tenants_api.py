import datetime

import pytest
from django.urls import reverse

from audit.models import AuditEvent
from organisations.tests.conftest import assign_buildings
from tenancies.models import Tenant

LIST = reverse("tenant-list")


def detail(tenant):
    return reverse("tenant-detail", args=[tenant.pk])


@pytest.mark.django_db
def test_a_tenant_is_added_with_their_number_as_typed(landlord):
    response = landlord.client.post(
        LIST, {"full_name": "Aline Uwase", "phone": "0788 123 456"}, format="json"
    )

    assert response.status_code == 201, response.json()
    tenant = Tenant.objects.get()
    assert tenant.phone == "+250788123456"
    assert tenant.phone_fingerprint is not None
    assert response.json()["linked"] is False


@pytest.mark.django_db
def test_one_phone_number_belongs_to_one_tenant_of_an_organisation(landlord, make_tenant):
    make_tenant(landlord.organisation, phone="+250788123456")

    response = landlord.client.post(
        LIST, {"full_name": "Someone else", "phone": "0788123456"}, format="json"
    )

    assert response.status_code == 400
    assert response.json()["errors"][0]["code"] == "tenant_phone_taken"


@pytest.mark.django_db
def test_the_same_person_can_rent_from_two_landlords(landlord, make_organisation, make_tenant):
    other, _ = make_organisation(name="Other homes")
    make_tenant(other, phone="+250788123456")

    response = landlord.client.post(
        LIST, {"full_name": "Aline", "phone": "+250788123456"}, format="json"
    )

    assert response.status_code == 201


@pytest.mark.django_db
def test_staff_see_name_phone_and_unit_only(landlord, staff_client, make_tenant, unit, make_lease):
    tenant = make_tenant(landlord.organisation, phone="+250788123456", notes="Pays early")
    make_lease(unit, tenant)
    assign_buildings(staff_client.membership, unit.building)

    response = staff_client.get(LIST)

    (row,) = response.json()["results"]
    assert set(row) == {"id", "organisation", "full_name", "phone", "current_unit", "archived"}
    assert row["current_unit"] == str(unit.pk)


@pytest.mark.django_db
def test_staff_cannot_change_tenants(staff_client):
    response = staff_client.post(LIST, {"full_name": "Aline"}, format="json")

    assert response.status_code == 403


@pytest.mark.django_db
def test_a_tenant_with_an_active_lease_is_not_archived(landlord, tenant, unit, make_lease):
    make_lease(unit, tenant)

    response = landlord.client.patch(detail(tenant), {"archived": True}, format="json")

    assert response.status_code == 400
    assert response.json()["errors"][0]["code"] == "has_active_lease"


@pytest.mark.django_db
def test_a_tenant_with_a_lease_is_archived_not_deleted(landlord, tenant, unit, make_lease):
    make_lease(unit, tenant, ended_on=datetime.date(2027, 6, 30))

    assert landlord.client.delete(detail(tenant)).status_code == 400
    assert (
        landlord.client.patch(detail(tenant), {"archived": True}, format="json").status_code == 200
    )


@pytest.mark.django_db
def test_a_tenant_without_history_can_be_deleted(landlord, tenant):
    assert landlord.client.delete(detail(tenant)).status_code == 204
    assert not Tenant.objects.exists()


@pytest.mark.django_db
def test_the_audit_log_shows_changes_without_personal_details(landlord, tenant):
    landlord.client.patch(detail(tenant), {"full_name": "Aline U."}, format="json")

    event = AuditEvent.objects.get(action="tenant.updated")
    assert event.changes == {"full_name": ["hidden", "hidden"]}
