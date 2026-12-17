"""Query count of the tenant's billing, measured with three rows: a query made once per row
shows up as a higher count, so a slow pattern fails here before it reaches users."""

import pytest
from django.urls import reverse

from billing.models import Invoice, Payment
from billing.tests.conftest import money

ROWS = 3


@pytest.fixture
def three_of_each(landlord, billed_lease):
    """Three payments (each with a receipt) and three more charges, one of each reversed."""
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
    for target in (Invoice.objects.filter(kind="utilities").first(), Payment.objects.first()):
        name = "invoice" if isinstance(target, Invoice) else "payment"
        landlord.client.post(
            reverse("reversal-list"), {name: str(target.pk), "reason": "Mistake"}, format="json"
        )


@pytest.mark.django_db
def test_my_billing(
    landlord, billed_lease, three_of_each, make_user, client_for, django_assert_num_queries
):
    billed_lease.tenant.user = make_user(landlord=False)
    billed_lease.tenant.save()
    client = client_for(billed_lease.tenant.user)

    # The charges with their reversals, then the payments with their receipts and reversals.
    with django_assert_num_queries(2):
        response = client.get(
            reverse("my-billing"), {"organisation": str(billed_lease.organisation_id)}
        )

    assert len(response.json()["payments"]) == ROWS
