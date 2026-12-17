"""Query counts of the billing lists, measured with three rows: a query made once per row
shows up as a higher count, so a slow pattern fails here before it reaches users."""

import pytest
from django.urls import reverse

from billing.tests.conftest import money

ROWS = 3


@pytest.fixture
def three_payments(landlord, billed_lease):
    for _ in range(ROWS):
        landlord.client.post(
            reverse("payment-list"),
            {
                "lease": str(billed_lease.pk),
                "amount": money(10_000),
                "paid_on": "2027-01-06",
                "method": "cash",
            },
            format="json",
        )
        landlord.client.post(
            reverse("invoice-list"),
            {
                "lease": str(billed_lease.pk),
                "kind": "utilities",
                "amount": money(5_000),
                "due_date": "2027-01-10",
            },
            format="json",
        )


@pytest.mark.django_db
@pytest.mark.parametrize("name", ["invoice-list", "payment-list", "receipt-list", "reversal-list"])
def test_billing_lists(landlord, three_payments, name, django_assert_max_num_queries):
    # Session, membership and the page; never one more per row.
    with django_assert_max_num_queries(4):
        response = landlord.client.get(reverse(name))

    assert response.status_code == 200
