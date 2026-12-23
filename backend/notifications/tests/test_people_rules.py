"""Who hears about leases, requests to join, landlord applications and memberships, and the
changes nobody is told about."""

from types import SimpleNamespace

import pytest
from django.urls import reverse

from notifications.kinds import Kind
from notifications.models import Notification
from notifications.tests.conftest import inbox, kinds, money
from organisations import landlords
from organisations.models import LandlordApplication, Role

SEND_REQUEST = reverse("my-tenant-request-list")


def as_request(user):
    return SimpleNamespace(user=user, META={}, request_id="")


@pytest.mark.django_db
def test_a_new_lease_asks_its_tenant_to_confirm(renter, landlord, unit, tenant):
    body = {
        "unit": str(unit.pk),
        "tenant": str(tenant.pk),
        "start_date": "2027-01-01",
        "rent": money(150_000),
        "rent_period_months": 1,
        "due_day": 5,
    }
    response = landlord.client.post(reverse("lease-list"), body, format="json")
    assert response.status_code == 201, response.json()

    (to_confirm,) = inbox(renter, Kind.LEASE_TO_CONFIRM)
    assert to_confirm.target_id == response.json()["id"]


@pytest.mark.django_db
def test_confirming_tells_the_landlord_and_a_new_term_asks_again(
    renter, manager, landlord, client_for, lease
):
    client_for(renter).post(reverse("my-lease-acknowledge", args=[lease.pk]))

    assert kinds(landlord.owner) == kinds(manager) == [Kind.LEASE_CONFIRMED]

    landlord.client.patch(
        reverse("lease-detail", args=[lease.pk]), {"rent": money(160_000)}, format="json"
    )

    assert kinds(renter) == [Kind.LEASE_TO_CONFIRM]


@pytest.mark.django_db
def test_ending_a_lease_tells_its_tenant(renter, landlord, lease):
    landlord.client.patch(
        reverse("lease-detail", args=[lease.pk]), {"ended_on": "2027-06-30"}, format="json"
    )

    (ended,) = inbox(renter, Kind.LEASE_ENDED)
    assert ended.values["ended_on"] == "2027-06-30"


@pytest.mark.django_db
def test_a_request_to_join_reaches_the_landlord_and_its_answer_the_renter(
    make_user, landlord, manager, client_for
):
    renter = make_user(landlord=False, full_name="Eric")
    client_for(renter).post(
        SEND_REQUEST,
        {"organisation": str(landlord.organisation.id), "message": "Flat 3"},
        format="json",
    )

    (received,) = inbox(landlord.owner, Kind.JOIN_REQUEST_RECEIVED)
    assert (received.values["name"], received.values["message"]) == ("Eric", "Flat 3")
    assert kinds(manager) == [Kind.JOIN_REQUEST_RECEIVED]
    assert inbox(renter) == []

    landlord.client.post(reverse("tenant-request-decline", args=[received.target_id]))

    (answer,) = inbox(renter, Kind.JOIN_REQUEST_DECIDED)
    assert answer.values["accepted"] is False
    assert answer.values["organisation_name"] == landlord.organisation.name


@pytest.mark.django_db
@pytest.mark.parametrize("approve", [True, False])
def test_the_applicant_hears_the_platform_decision(make_user, approve):
    applicant = make_user(landlord=False)
    reviewer = make_user(landlord=False, is_staff=True)
    application = LandlordApplication.objects.create(
        user=applicant, organisation_name="Akagera Homes", unit_count=4, area="Kigali"
    )

    if approve:
        landlords.approve(as_request(reviewer), application)
    else:
        landlords.reject(as_request(reviewer), application, "Unknown area.")

    (decided,) = inbox(applicant, Kind.LANDLORD_DECIDED)
    assert decided.values["approved"] is approve
    assert decided.values.get("reason") == (None if approve else "Unknown area.")


@pytest.mark.django_db
def test_an_invited_person_hears_it_and_the_owner_hears_when_they_join(
    landlord, make_user, client_for
):
    newcomer = make_user(phone="+250788999111")
    response = landlord.client.post(
        reverse("member-invitation-list"), {"contact": "0788 999 111", "role": Role.MANAGER}
    )
    assert response.status_code == 201, response.json()
    (invited,) = inbox(newcomer, Kind.MEMBER_INVITED)
    assert invited.values["role"] == "manager"
    assert inbox(landlord.owner) == []

    client_for(newcomer).post(reverse("my-invitation-accept", args=[response.json()["id"]]))

    (joined,) = inbox(landlord.owner, Kind.MEMBER_JOINED)
    assert joined.values["role"] == "manager"
    assert inbox(newcomer, Kind.MEMBERSHIP_CHANGED) == []


@pytest.mark.django_db
def test_property_changes_notify_nobody(landlord, manager, unit):
    landlord.client.patch(
        reverse("building-detail", args=[unit.building_id]), {"name": "Renamed"}, format="json"
    )

    assert not Notification.objects.exists()


@pytest.mark.django_db
def test_an_import_notifies_nobody(landlord, manager):
    row = {
        "row": 1,
        "building_name": "Kigali Heights",
        "building_address": "KG 7 Ave, Kacyiru",
        "unit_name": "A1",
        "unit_type": "apartment",
        "full_name": "Tenant 1",
        "start_date": "2026-06-01",
        "rent": money(150_000),
        "rent_period_months": 1,
        "due_day": 5,
        "balance_owed": money(300_000),
    }
    response = landlord.client.post(
        reverse("import-list"), {"rows": [row]}, format="json", HTTP_IDEMPOTENCY_KEY="import-1"
    )
    assert response.status_code == 201, response.json()

    assert not Notification.objects.exists()
