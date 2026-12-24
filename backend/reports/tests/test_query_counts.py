"""Query counts of the report and the statement, measured with three leases: a query made
once per lease shows up as a higher count."""

import pytest

from billing.tests.conftest import DAY, bill
from reports.tests.conftest import INCOME_EXPENSES, JANUARY, STATEMENT, pay

ROWS = 3


@pytest.fixture
def leases(landlord, make_building, make_unit, make_tenant, make_lease):
    building = make_building(landlord.organisation)
    for number in range(ROWS):
        unit = make_unit(building, name=f"A{number}")
        tenant = make_tenant(landlord.organisation, full_name=f"Tenant {number}")
        lease = make_lease(unit, tenant, start_date=DAY, billing_starts_on=DAY)
        bill(lease, DAY)
        pay(landlord.client, lease, 50_000)


@pytest.mark.django_db
def test_income_and_expenses(landlord, leases, django_assert_num_queries):
    with django_assert_num_queries(4):
        response = landlord.client.get(INCOME_EXPENSES, JANUARY)

    assert response.json()["received"]["amount"] == "150000.00"


@pytest.mark.django_db
def test_statement(landlord, leases, django_assert_num_queries):
    with django_assert_num_queries(7):
        response = landlord.client.get(STATEMENT, JANUARY)

    assert response.status_code == 200
