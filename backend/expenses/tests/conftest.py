import uuid

import pytest
from django.urls import reverse

from maintenance.tests import conftest as repair_fixtures
from sync.tests.test_push import change
from tenancies.tests.conftest import money

# The organisation, property, tenancy and repair fixtures, shared with these tests.
make_user = repair_fixtures.make_user
make_organisation = repair_fixtures.make_organisation
add_member = repair_fixtures.add_member
client_for = repair_fixtures.client_for
landlord = repair_fixtures.landlord
make_building = repair_fixtures.make_building
make_unit = repair_fixtures.make_unit
make_tenant = repair_fixtures.make_tenant
make_lease = repair_fixtures.make_lease
unit = repair_fixtures.unit
tenant = repair_fixtures.tenant
renter = repair_fixtures.renter
lease = repair_fixtures.lease
manager = repair_fixtures.manager
staff = repair_fixtures.staff
repair = repair_fixtures.repair

EXPENSES = reverse("expense-list")
PAID_ON = "2026-12-20"


def cost(repair, amount=25_000, **fields):
    return {
        "repair": str(repair.pk),
        "amount": money(amount),
        "paid_on": PAID_ON,
        "method": "mobile_money",
        "paid_to": "Claude the plumber",
        **fields,
    }


@pytest.fixture
def expense(landlord, repair):
    response = landlord.client.post(EXPENSES, cost(repair), format="json")
    assert response.status_code == 201, response.json()
    return response.json()


def offline_cost(repair, record_id=None, **fields):
    """A cost recorded on a phone without a connection, as sync pushes it."""
    values = cost(repair, **fields)
    return change(
        "expenses",
        "create",
        record_id or uuid.uuid4(),
        fields={name: {"value": value} for name, value in values.items()},
        organisation=repair.organisation_id,
    )
