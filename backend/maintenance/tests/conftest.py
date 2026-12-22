import uuid

import pytest
from django.urls import reverse

from maintenance.models import RepairRequest
from organisations.models import Role
from sync.tests.test_push import change
from tenancies.tests import conftest as tenancy_fixtures

# The organisation, property and tenancy fixtures, shared with these tests.
make_user = tenancy_fixtures.make_user
make_organisation = tenancy_fixtures.make_organisation
add_member = tenancy_fixtures.add_member
client_for = tenancy_fixtures.client_for
landlord = tenancy_fixtures.landlord
make_building = tenancy_fixtures.make_building
make_unit = tenancy_fixtures.make_unit
make_tenant = tenancy_fixtures.make_tenant
make_lease = tenancy_fixtures.make_lease
unit = tenancy_fixtures.unit
tenant = tenancy_fixtures.tenant

REPORT = reverse("my-repair-list")
ACT = reverse("repair-update-list")
TENANT_ACT = reverse("my-repair-update-list")


@pytest.fixture
def renter(make_user, tenant):
    """The tenant's own account, linked to the landlord's tenant record."""
    user = make_user(landlord=False, full_name="Aline Uwase")
    tenant.user = user
    tenant.save(update_fields=["user", "updated_at"])
    return user


@pytest.fixture
def lease(make_lease, unit, tenant):
    return make_lease(unit, tenant)


@pytest.fixture
def manager(landlord, add_member):
    return add_member(landlord.organisation, Role.MANAGER).user


@pytest.fixture
def staff(landlord, add_member, make_user):
    return add_member(landlord.organisation, Role.STAFF, make_user(full_name="Jean Staff")).user


@pytest.fixture
def repair(renter, lease, client_for):
    """A problem the tenant reported in their unit."""
    response = client_for(renter).post(
        REPORT,
        {
            "lease": str(lease.pk),
            "category": "water",
            "urgency": "urgent",
            "description": "The kitchen tap leaks.",
        },
        format="json",
    )
    assert response.status_code == 201, response.json()
    return RepairRequest.objects.get(pk=response.json()["id"])


def act(client, repair, kind, **fields):
    """An action by a member; returns the response."""
    return client.post(ACT, {"repair": str(repair.pk), "kind": kind, **fields}, format="json")


def tenant_act(client, repair, kind, **fields):
    return client.post(
        TENANT_ACT, {"repair": str(repair.pk), "kind": kind, **fields}, format="json"
    )


def offline_action(repair, kind, record_id=None, **fields):
    """An action made on a phone without a connection, as sync pushes it."""
    values = {"repair": str(repair.pk), "kind": kind, **fields}
    return change(
        "repair_updates",
        "create",
        record_id or uuid.uuid4(),
        fields={name: {"value": value} for name, value in values.items()},
        organisation=repair.organisation_id,
    )
