"""Query counts of list endpoints, measured with three rows: a query made once per row
shows up as a higher count, so a slow pattern fails here before it reaches users."""

import datetime

import pytest
from django.urls import reverse

from tenancies.models import DepositEntry
from tenancies.tests.conftest import rwf

ROWS = 3


@pytest.fixture
def three_leases(landlord, make_building, make_unit, make_tenant, make_lease):
    building = make_building(landlord.organisation)
    leases = []
    for number in range(ROWS):
        tenant = make_tenant(landlord.organisation, full_name=f"Tenant {number}")
        lease = make_lease(make_unit(building, name=f"A{number}"), tenant)
        received = DepositEntry(
            organisation=landlord.organisation,
            lease=lease,
            kind=DepositEntry.Kind.RECEIVED,
            entry_date=datetime.date(2027, 1, 1),
        )
        received.amount = rwf(100_000)
        received.save()
        leases.append(lease)
    return leases


@pytest.mark.django_db
@pytest.mark.parametrize(
    ("name", "queries"),
    # Leases also read the organisation's currency once, to check amounts.
    [("tenant", 2), ("lease", 3), ("deposit-entry", 2)],
)
def test_tenancy_lists(name, queries, landlord, three_leases, django_assert_num_queries):
    with django_assert_num_queries(queries):
        response = landlord.client.get(reverse(f"{name}-list"))

    assert len(response.json()["results"]) == ROWS
