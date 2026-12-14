import datetime

import pytest
from django.urls import reverse
from django.utils import timezone

from tenancies.models import Lease
from tenancies.tests.conftest import START, money

LIST = reverse("lease-list")


def detail(lease):
    return reverse("lease-detail", args=[lease.pk])


def new_lease(unit, tenant, **fields):
    return {
        "unit": str(unit.pk),
        "tenant": str(tenant.pk),
        "start_date": str(START),
        "rent": money(150_000),
        "rent_period_months": 1,
        "due_day": 5,
        **fields,
    }


@pytest.mark.django_db
def test_a_lease_records_the_terms(landlord, unit, tenant):
    response = landlord.client.post(
        LIST,
        new_lease(unit, tenant, deposit=money(300_000), notice_days=30, end_date="2027-12-31"),
        format="json",
    )

    assert response.status_code == 201, response.json()
    lease = Lease.objects.get()
    assert str(lease.rent) == "RWF 150,000"
    assert str(lease.deposit) == "RWF 300,000"
    assert response.json()["acknowledged"] is False


@pytest.mark.django_db
def test_amounts_are_in_the_organisation_currency(landlord, unit, tenant):
    response = landlord.client.post(
        LIST,
        new_lease(unit, tenant, rent={"amount": "100.00", "currency": "USD"}),
        format="json",
    )

    assert response.status_code == 400
    assert response.json()["errors"][0]["field"] == "rent"


@pytest.mark.django_db
def test_a_unit_has_one_active_lease(landlord, unit, tenant, make_tenant, make_lease):
    make_lease(unit, tenant)
    other = make_tenant(landlord.organisation, full_name="Eric")

    response = landlord.client.post(LIST, new_lease(unit, other), format="json")

    assert response.status_code == 400
    assert response.json()["errors"][0]["code"] == "unit_has_lease"


@pytest.mark.django_db
def test_after_ending_a_lease_the_unit_can_be_let_again(
    landlord, unit, tenant, make_tenant, make_lease
):
    lease = make_lease(unit, tenant)
    ended = landlord.client.patch(detail(lease), {"ended_on": "2027-06-30"}, format="json")
    other = make_tenant(landlord.organisation, full_name="Eric")

    response = landlord.client.post(
        LIST, new_lease(unit, other, start_date="2027-07-01"), format="json"
    )

    assert ended.status_code == 200
    assert response.status_code == 201


@pytest.mark.django_db
def test_a_lease_cannot_end_before_it_starts(landlord, unit, tenant):
    response = landlord.client.post(
        LIST, new_lease(unit, tenant, end_date="2026-12-31"), format="json"
    )

    assert response.status_code == 400
    assert response.json()["errors"][0]["code"] == "before_start"


@pytest.mark.django_db
def test_changing_a_key_term_asks_the_tenant_to_confirm_again(landlord, unit, tenant, make_lease):
    lease = make_lease(unit, tenant, acknowledged_at=timezone.now())

    landlord.client.patch(detail(lease), {"rent": money(160_000)}, format="json")

    lease.refresh_from_db()
    assert lease.acknowledged_at is None


@pytest.mark.django_db
def test_ending_a_confirmed_lease_keeps_the_confirmation(landlord, unit, tenant, make_lease):
    lease = make_lease(unit, tenant, acknowledged_at=timezone.now())

    landlord.client.patch(detail(lease), {"ended_on": "2027-06-30"}, format="json")

    lease.refresh_from_db()
    assert lease.acknowledged_at is not None


@pytest.mark.django_db
def test_staff_do_not_see_leases(staff_client):
    assert staff_client.get(LIST).status_code == 403


@pytest.mark.django_db
def test_a_confirmed_lease_is_ended_not_deleted(landlord, unit, tenant, make_lease):
    lease = make_lease(unit, tenant, acknowledged_at=timezone.now())

    assert landlord.client.delete(detail(lease)).status_code == 400
    assert Lease.objects.exists()


@pytest.mark.django_db
def test_a_lease_without_history_can_be_deleted(landlord, unit, tenant, make_lease):
    lease = make_lease(unit, tenant)

    assert landlord.client.delete(detail(lease)).status_code == 204


@pytest.mark.django_db
def test_a_let_unit_and_its_building_are_archived_not_deleted(landlord, unit, tenant, make_lease):
    make_lease(unit, tenant, ended_on=datetime.date(2027, 6, 30))

    unit_response = landlord.client.delete(reverse("unit-detail", args=[unit.pk]))
    building_response = landlord.client.delete(reverse("building-detail", args=[unit.building_id]))

    assert unit_response.status_code == 400
    assert unit_response.json()["errors"][0]["code"] == "has_leases"
    assert building_response.status_code == 400
