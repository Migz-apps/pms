"""Platform team accounts never become landlords, tenants or staff in the phone app."""

import uuid

import pytest
from rest_framework.test import APIClient

from countries.models import Country
from organisations.models import Organisation

pytestmark = pytest.mark.django_db


@pytest.fixture
def team_phone(make_member):
    client = APIClient()
    client.force_authenticate(make_member())
    return client


def test_a_team_account_cannot_ask_for_landlord_access(team_phone):
    body = {"organisation_name": "Mine", "unit_count": 3, "area": "Kigali"}

    response = team_phone.post("/api/v1/landlord-applications", body, format="json")

    assert response.status_code == 403
    assert response.json()["code"] == "platform_account"


def test_a_team_account_cannot_ask_to_join_a_landlord(team_phone):
    organisation = Organisation.objects.create(name="Homes", country=Country.objects.get(pk="RW"))
    body = {"organisation": str(organisation.pk), "message": ""}

    response = team_phone.post("/api/v1/my-tenant-requests", body, format="json")

    assert response.json()["code"] == "platform_account"


def test_a_team_account_cannot_use_a_tenant_invitation(team_phone):
    response = team_phone.post("/api/v1/invitations/redeem", {"code": "ABCD-EFGH"}, format="json")

    assert response.json()["code"] == "platform_account"


def test_a_team_account_cannot_accept_a_staff_invitation(team_phone):
    response = team_phone.post(f"/api/v1/my-invitations/{uuid.uuid4()}/accept", format="json")

    assert response.json()["code"] == "platform_account"
