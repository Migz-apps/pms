import pytest
from django.urls import reverse

from billing.tests import conftest as billing_fixtures
from ledger.tests.conftest import post_deposit
from tenancies.tests.conftest import money

# The organisation, property, tenancy and billing fixtures, shared with these tests; billing
# runs on 6 January 2027 (billing_day).
make_user = billing_fixtures.make_user
make_organisation = billing_fixtures.make_organisation
add_member = billing_fixtures.add_member
client_for = billing_fixtures.client_for
landlord = billing_fixtures.landlord
staff_client = billing_fixtures.staff_client
make_building = billing_fixtures.make_building
make_unit = billing_fixtures.make_unit
make_tenant = billing_fixtures.make_tenant
make_lease = billing_fixtures.make_lease
unit = billing_fixtures.unit
tenant = billing_fixtures.tenant
billed_lease = billing_fixtures.billed_lease
billing_day = billing_fixtures.billing_day

INCOME_EXPENSES = reverse("income-expenses")
STATEMENT = reverse("statement")
JANUARY = {"from": "2027-01-01", "to": "2027-01-31"}


def pay(client, lease, amount):
    body = {
        "lease": str(lease.pk),
        "amount": money(amount),
        "method": "cash",
        "paid_on": "2027-01-06",
    }
    response = client.post(reverse("payment-list"), body, format="json")
    assert response.status_code == 201, response.json()
    return response.json()["id"]


def charge(client, lease, kind, amount):
    body = {"lease": str(lease.pk), "kind": kind, "amount": money(amount), "due_date": "2027-01-10"}
    response = client.post(reverse("invoice-list"), body, format="json")
    assert response.status_code == 201, response.json()


def spend(client, category, amount, **fields):
    body = {
        "category": category,
        "amount": money(amount),
        "paid_on": "2027-01-06",
        "method": "cash",
        **fields,
    }
    response = client.post(reverse("expense-list"), body, format="json")
    assert response.status_code == 201, response.json()
    return response.json()["id"]


@pytest.fixture
def january(landlord, billed_lease):
    """January 2027 on one lease: rent 150,000 issued, a service charge of 20,000 and an
    opening balance of 40,000 added, 100,000 paid, a deposit of 300,000 received and 50,000
    of it kept; 80,000 of staff wages for every building and 10,000 of cleaning for the
    lease's building."""
    client = landlord.client
    charge(client, billed_lease, "service_charge", 20_000)
    charge(client, billed_lease, "opening_balance", 40_000)
    pay(client, billed_lease, 100_000)
    post_deposit(billed_lease, 300_000)
    post_deposit(billed_lease, 50_000, "deduction")
    spend(client, "staff", 80_000)
    spend(client, "cleaning", 10_000, building=str(billed_lease.unit.building_id))
    return billed_lease
