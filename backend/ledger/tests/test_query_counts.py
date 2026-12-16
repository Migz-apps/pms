"""Query counts of the balances list, measured with three rows: a query made once per row
shows up as a higher count."""

import pytest
from django.urls import reverse

from ledger.tests.conftest import post_deposit

ROWS = 3


@pytest.mark.django_db
@pytest.mark.parametrize("by", ["tenant", "unit", "building", "organisation"])
def test_balance_list(
    by, landlord, make_building, make_unit, make_tenant, make_lease, django_assert_num_queries
):
    for number in range(ROWS):
        building = make_building(landlord.organisation, name=f"Block {number}")
        lease = make_lease(
            make_unit(building), make_tenant(landlord.organisation, full_name=f"T{number}")
        )
        post_deposit(lease, 100_000)

    # The membership, the organisation's country (its currency) and the balances.
    with django_assert_num_queries(3):
        response = landlord.client.get(reverse("balance-list"), {"by": by})

    assert len(response.json()["results"]) == (1 if by == "organisation" else ROWS)
