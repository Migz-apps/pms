"""Reversals of invoices and payments: the deposit safeguards."""

import datetime

import pytest
from django.urls import reverse

from audit.models import AuditEvent
from billing import dates, reversals
from billing.models import Invoice, Reversal
from billing.serializers import ReversalSerializer
from billing.tests.conftest import bill, money
from ledger.balances import balances
from organisations.models import Role

REVERSALS = reverse("reversal-list")
EIGHT_DAYS_MS = 8 * 24 * 60 * 60 * 1000


@pytest.fixture
def paid(landlord, billed_lease):
    """A payment of RWF 100,000 on the lease; returns its ID."""
    response = landlord.client.post(
        reverse("payment-list"),
        {
            "lease": str(billed_lease.pk),
            "amount": money(100_000),
            "paid_on": "2027-01-06",
            "method": "cash",
        },
        format="json",
    )
    return response.json()["id"]


def owed(lease):
    (row,) = balances(lease.organisation, "tenant")
    return row["owed"]


@pytest.mark.django_db
def test_an_owner_reverses_a_payment_with_the_reason(landlord, billed_lease, paid):
    response = landlord.client.post(
        REVERSALS, {"payment": paid, "reason": "Recorded twice"}, format="json"
    )

    assert response.status_code == 201, response.json()
    assert owed(billed_lease) == 150_000 * 100
    reversal = Reversal.objects.get()
    assert (reversal.reversed_on, reversal.recorded_by) == (dates.made_day(), landlord.owner)
    event = AuditEvent.objects.get(action="payment.reversed")
    assert event.payment_status == "reversed"


@pytest.mark.django_db
def test_a_record_is_reversed_once(landlord, paid):
    body = {"payment": paid, "reason": "Recorded twice"}
    landlord.client.post(REVERSALS, body, format="json")

    again = landlord.client.post(REVERSALS, body, format="json")

    assert again.status_code == 400
    assert again.json()["errors"][0]["code"] == "already_reversed"


@pytest.mark.django_db
def test_managers_cannot_reverse(landlord, paid, add_member, client_for):
    manager = add_member(landlord.organisation, Role.MANAGER).user

    response = client_for(manager, landlord.organisation).post(
        REVERSALS, {"payment": paid, "reason": "Recorded twice"}, format="json"
    )

    assert response.status_code == 403


@pytest.mark.django_db
def test_after_seven_days_only_the_platform_team_reverses(
    landlord, billed_lease, paid, monkeypatch, rf
):
    later = dates.now_ms() + EIGHT_DAYS_MS
    monkeypatch.setattr(dates, "now_ms", lambda: later)
    body = {"payment": paid, "reason": "Asked by the owner"}

    response = landlord.client.post(REVERSALS, body, format="json")

    assert response.json()["errors"][0]["code"] == "reversal_window_passed"
    request = rf.post("/admin/")
    request.user = landlord.owner
    serializer = ReversalSerializer(
        data=body, context={"request": request, "organisation": landlord.organisation}
    )
    serializer.is_valid(raise_exception=True)
    reversals.reverse(request, None, serializer, by_platform=True)
    assert owed(billed_lease) == 150_000 * 100


@pytest.mark.django_db
def test_an_invoice_with_a_credit_is_reversed_after_its_credit(landlord, billed_lease):
    billed_lease.ended_on = datetime.date(2027, 1, 20)
    billed_lease.save()
    bill(billed_lease, datetime.date(2027, 1, 20))
    january = Invoice.objects.get(kind="rent")
    credit = Invoice.objects.get(kind="credit")

    first = landlord.client.post(
        REVERSALS, {"invoice": str(january.pk), "reason": "Never let"}, format="json"
    )
    landlord.client.post(
        REVERSALS, {"invoice": str(credit.pk), "reason": "Never let"}, format="json"
    )
    then = landlord.client.post(
        REVERSALS, {"invoice": str(january.pk), "reason": "Never let"}, format="json"
    )

    assert first.json()["errors"][0]["code"] == "credit_not_reversed"
    assert then.status_code == 201, then.json()
    assert owed(billed_lease) == 0


@pytest.mark.django_db
@pytest.mark.parametrize("body", [{}, {"invoice": None, "payment": None}])
def test_a_reversal_names_one_record(landlord, body):
    response = landlord.client.post(REVERSALS, {**body, "reason": "Wrong"}, format="json")

    assert response.status_code == 400
    assert response.json()["errors"][0]["code"] == "required"
