import pytest
from django.urls import reverse

from tenancies.models import DepositEntry
from tenancies.tests.conftest import money, rwf

MINE = reverse("my-lease-list")
DEPOSITS = reverse("deposit-entry-list")


@pytest.fixture
def renting(landlord, tenant, unit, make_lease, make_user, client_for):
    """The tenant uses the app; returns (their lease, their client)."""
    tenant.user = make_user(landlord=False)
    tenant.save()
    lease = make_lease(
        unit,
        tenant,
        deposit=rwf(300_000),
        late_fee_kind="percent",
        late_fee_percent="5.00",
        late_fee_grace_days=3,
    )
    return lease, client_for(tenant.user)


def record(landlord, lease, kind, amount, **fields):
    response = landlord.client.post(
        DEPOSITS,
        {
            "lease": str(lease.pk),
            "kind": kind,
            "amount": money(amount),
            "entry_date": "2027-01-01",
            **fields,
        },
        format="json",
    )
    assert response.status_code == 201, response.json()
    return response.json()["id"]


def shown(client):
    (lease,) = client.get(MINE).json()["results"]
    return lease


@pytest.mark.django_db
def test_the_tenant_sees_the_late_fee_they_confirm(renting):
    _, client = renting

    lease = shown(client)

    assert lease["late_fee_kind"] == "percent"
    assert lease["late_fee_percent"] == "5.00"
    assert lease["late_fee_grace_days"] == 3
    assert lease["late_fee_amount"] is None


@pytest.mark.django_db
def test_the_tenant_sees_the_deposit_held_and_its_entries(landlord, renting):
    lease, client = renting
    record(landlord, lease, "received", 300_000, reason="Cash, counted twice")
    record(landlord, lease, "deduction", 20_000, reason="Broken window")

    shown_lease = shown(client)

    assert shown_lease["deposit_held"] == money(280_000)
    received, deduction = shown_lease["deposit_entries"]
    # The reason of a deduction explains money kept; other notes stay the landlord's.
    assert (received["kind"], received["reason"]) == ("received", "")
    assert (deduction["amount"], deduction["reason"]) == (money(20_000), "Broken window")
    assert "recorded_by" not in deduction


@pytest.mark.django_db
def test_a_reversed_deposit_entry_no_longer_counts(landlord, renting):
    lease, client = renting
    received = record(landlord, lease, "received", 300_000)
    record(landlord, lease, "received", 100_000)
    record(landlord, lease, "reversal", 300_000, reverses=received, reason="Wrong lease")

    shown_lease = shown(client)

    assert shown_lease["deposit_held"] == money(100_000)
    entries = {entry["id"]: entry for entry in shown_lease["deposit_entries"]}
    reversal = entries[str(DepositEntry.objects.get(kind="reversal").pk)]
    assert entries[received]["reversed"] is True
    assert (reversal["reverses"], reversal["reason"]) == (received, "Wrong lease")


@pytest.mark.django_db
def test_no_deposit_yet(renting):
    _, client = renting

    lease = shown(client)

    assert (lease["deposit_held"], lease["deposit_entries"]) == (money(0), [])
