"""Payments, charges and reversals made offline, and billing records sent to phones."""

import uuid

import pytest

from billing.models import Invoice, Payment, Receipt
from billing.tests.conftest import money
from ledger.models import LedgerTransaction
from sync.tests.test_pull import pull
from sync.tests.test_push import change, push


def offline(entity, lease, fields, record_id=None, minutes_ago=20):
    return change(
        entity,
        "create",
        record_id or uuid.uuid4(),
        fields={name: {"value": value} for name, value in fields.items()},
        organisation=lease.organisation.pk,
        minutes_ago=minutes_ago,
    )


def cash(lease, record_id=None):
    return offline(
        "payments",
        lease,
        {
            "lease": str(lease.pk),
            "amount": money(50_000),
            "paid_on": "2027-01-06",
            "method": "cash",
        },
        record_id,
    )


@pytest.mark.django_db
def test_a_payment_sent_again_under_a_new_change_id_is_recorded_once(landlord, billed_lease):
    """As when a phone resends after the change IDs have expired (50 days)."""
    create = cash(billed_lease)
    (first,) = push(landlord.client, create)

    (again,) = push(landlord.client, {**create, "id": str(uuid.uuid4())})

    assert (first["status"], again["status"]) == ("applied", "applied")
    assert again["record_id"] == first["record_id"]
    assert Payment.objects.get().client_id == create["record_id"]
    assert Receipt.objects.count() == 1
    assert LedgerTransaction.objects.filter(kind="payment").count() == 1


@pytest.mark.django_db
def test_a_payment_not_sent_yet_can_be_reversed_in_the_same_push(landlord, billed_lease):
    payment_id = uuid.uuid4()
    reversal = offline(
        "reversals",
        billed_lease,
        {"payment": str(payment_id), "reason": "Wrong tenant"},
        minutes_ago=10,
    )

    results = push(landlord.client, cash(billed_lease, payment_id), reversal)

    assert [result["status"] for result in results] == ["applied", "applied"]
    assert Payment.objects.get().reversal.reason == "Wrong tenant"


@pytest.mark.django_db
def test_a_charge_made_offline_gets_its_number_on_the_server(landlord, billed_lease):
    create = offline(
        "invoices",
        billed_lease,
        {
            "lease": str(billed_lease.pk),
            "kind": "utilities",
            "amount": money(12_000),
            "due_date": "2027-01-15",
            "note": "Water, December",
        },
    )

    (result,) = push(landlord.client, create)

    assert result["status"] == "applied", result
    assert result["record"]["number"].endswith("-000002")
    assert Invoice.objects.get(kind="utilities").client_id == create["record_id"]


@pytest.mark.django_db
def test_receipts_and_invoices_reach_owners_not_staff(landlord, billed_lease, staff_client):
    push(landlord.client, cash(billed_lease))

    owner_changes = pull(landlord.client)["changes"]
    staff_changes = pull(staff_client)["changes"]

    assert len(owner_changes["invoices"]) == 1
    assert len(owner_changes["payments"]) == 1
    (receipt,) = owner_changes["receipts"]
    assert receipt["lease"] == str(billed_lease.pk)
    for entity in ("invoices", "payments", "receipts", "reversals"):
        assert staff_changes[entity] == []


@pytest.mark.django_db
def test_rent_and_receipts_cannot_be_made_on_a_phone(landlord, billed_lease):
    rent = offline(
        "invoices",
        billed_lease,
        {
            "lease": str(billed_lease.pk),
            "kind": "rent",
            "amount": money(1),
            "due_date": "2027-01-15",
        },
    )
    receipt = offline("receipts", billed_lease, {"payment": str(uuid.uuid4())})

    results = push(landlord.client, rent, receipt)

    assert [result["status"] for result in results] == ["rejected", "rejected"]
