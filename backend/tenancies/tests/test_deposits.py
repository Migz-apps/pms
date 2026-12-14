import pytest
from django.db import DatabaseError, transaction
from django.urls import reverse

from audit.models import AuditEvent
from tenancies.models import DepositEntry
from tenancies.tests.conftest import money

LIST = reverse("deposit-entry-list")


@pytest.fixture
def lease(unit, tenant, make_lease):
    return make_lease(unit, tenant)


def entry(lease, kind, amount, **fields):
    return {
        "lease": str(lease.pk),
        "kind": kind,
        "amount": money(amount),
        "entry_date": "2027-01-01",
        **fields,
    }


@pytest.mark.django_db
def test_received_then_partly_refunded(landlord, lease):
    received = landlord.client.post(LIST, entry(lease, "received", 300_000), format="json")
    refund = landlord.client.post(LIST, entry(lease, "refund", 200_000), format="json")

    assert received.status_code == 201, received.json()
    assert refund.status_code == 201, refund.json()
    assert DepositEntry.objects.get(kind="received").recorded_by == landlord.owner


@pytest.mark.django_db
def test_nothing_more_than_held_goes_back(landlord, lease):
    landlord.client.post(LIST, entry(lease, "received", 100_000), format="json")

    response = landlord.client.post(LIST, entry(lease, "refund", 100_001), format="json")

    assert response.status_code == 400
    assert response.json()["errors"][0]["code"] == "more_than_held"


@pytest.mark.django_db
def test_a_deduction_says_why(landlord, lease):
    landlord.client.post(LIST, entry(lease, "received", 100_000), format="json")

    response = landlord.client.post(LIST, entry(lease, "deduction", 20_000), format="json")

    assert response.status_code == 400
    assert response.json()["errors"][0]["code"] == "reason_required"


@pytest.mark.django_db
def test_entries_cannot_be_changed_or_removed_through_the_api(landlord, lease):
    created = landlord.client.post(LIST, entry(lease, "received", 100_000), format="json").json()
    url = reverse("deposit-entry-detail", args=[created["id"]])

    assert landlord.client.patch(url, {"kind": "refund"}, format="json").status_code == 405
    assert landlord.client.delete(url).status_code == 405


@pytest.mark.django_db
def test_the_database_refuses_changes_to_entries(landlord, lease):
    landlord.client.post(LIST, entry(lease, "received", 100_000), format="json")

    with pytest.raises(DatabaseError, match="append-only"), transaction.atomic():
        DepositEntry.objects.update(reason="changed")
    with pytest.raises(DatabaseError, match="append-only"), transaction.atomic():
        DepositEntry.objects.all().delete()


@pytest.mark.django_db
def test_each_entry_is_a_money_event_in_the_audit_log(landlord, lease):
    landlord.client.post(LIST, entry(lease, "received", 300_000), format="json")

    event = AuditEvent.objects.get(action="deposit.recorded")
    assert str(event.amount) == "RWF 300,000"


@pytest.mark.django_db
def test_staff_do_not_see_deposits(staff_client):
    assert staff_client.get(LIST).status_code == 403
