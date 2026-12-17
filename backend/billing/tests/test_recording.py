"""Payments and one-off charges recorded by hand, through the API."""

import datetime

import pytest
from django.urls import reverse

from audit.models import AuditEvent
from billing import dates
from billing.models import Invoice, Payment, Receipt
from billing.tests.conftest import money, rwf
from ledger.models import LedgerLine
from organisations.models import Role

PAYMENTS = reverse("payment-list")
INVOICES = reverse("invoice-list")


def payment(lease, amount=100_000, **fields):
    fields.setdefault("paid_on", "2027-01-06")
    return {"lease": str(lease.pk), "amount": money(amount), "method": "mobile_money", **fields}


def charge(lease, kind="service_charge", amount=20_000, **fields):
    fields.setdefault("due_date", "2027-01-10")
    return {"lease": str(lease.pk), "kind": kind, "amount": money(amount), **fields}


@pytest.mark.django_db
def test_a_payment_gets_a_receipt_with_what_is_still_owed(landlord, billed_lease):
    response = landlord.client.post(
        PAYMENTS, payment(billed_lease, reference="MP27010612"), format="json"
    )

    assert response.status_code == 201, response.json()["errors"]
    recorded = Payment.objects.get()
    assert (recorded.channel, recorded.recorded_by) == ("by_hand", landlord.owner)
    receipt = Receipt.objects.get()
    assert receipt.payment == recorded
    assert receipt.number == "RCT-2027-000001"
    assert receipt.balance_after == rwf(50_000)
    assert receipt.issued_on == dates.made_day()


@pytest.mark.django_db
def test_a_payment_is_money_received_and_audited(landlord, billed_lease):
    landlord.client.post(PAYMENTS, payment(billed_lease), format="json")

    lines = LedgerLine.objects.filter(transaction__kind="payment")
    assert sorted((line.account.code, line.amount_hundredths) for line in lines) == [
        ("money_received", 10_000_000),
        ("tenants_owe", -10_000_000),
    ]
    event = AuditEvent.objects.get(action="payment.recorded")
    assert (event.amount, event.payment_status) == (rwf(100_000), "recorded")


@pytest.mark.django_db
@pytest.mark.parametrize(
    ("fields", "code"),
    [
        ({"amount": money(0)}, "amount_not_positive"),
        ({"paid_on": "2099-01-01"}, "date_in_future"),
        ({"amount": {"amount": "100.00", "currency": "USD"}}, "wrong_currency"),
    ],
)
def test_wrong_payments_are_refused(landlord, billed_lease, fields, code):
    response = landlord.client.post(PAYMENTS, {**payment(billed_lease), **fields}, format="json")

    assert response.status_code == 400
    assert response.json()["errors"][0]["code"] == code
    assert not Payment.objects.exists()


@pytest.mark.django_db
def test_managers_record_payments_and_staff_see_no_billing(
    landlord, billed_lease, add_member, client_for, staff_client
):
    manager = add_member(landlord.organisation, Role.MANAGER).user
    as_manager = client_for(manager, landlord.organisation)

    assert as_manager.post(PAYMENTS, payment(billed_lease), format="json").status_code == 201
    assert staff_client.get(INVOICES).status_code == 403
    assert staff_client.post(PAYMENTS, payment(billed_lease), format="json").status_code == 403


@pytest.mark.django_db
def test_a_one_off_charge_is_issued_and_owed(landlord, billed_lease):
    response = landlord.client.post(INVOICES, charge(billed_lease), format="json")

    assert response.status_code == 201, response.json()["errors"]
    added = Invoice.objects.get(kind="service_charge")
    assert added.number.endswith("-000002")
    assert (added.issue_date, added.due_date) == (dates.made_day(), datetime.date(2027, 1, 10))
    lines = LedgerLine.objects.filter(transaction__source_id=str(added.pk))
    assert {line.account.code for line in lines} == {"tenants_owe", "service_charge_income"}


@pytest.mark.django_db
def test_an_opening_balance_stays_out_of_income(landlord, billed_lease):
    landlord.client.post(INVOICES, charge(billed_lease, kind="opening_balance"), format="json")

    added = Invoice.objects.get(kind="opening_balance")
    lines = LedgerLine.objects.filter(transaction__source_id=str(added.pk))
    assert {line.account.code for line in lines} == {"tenants_owe", "opening_balances"}


@pytest.mark.django_db
@pytest.mark.parametrize(
    ("fields", "code"),
    [
        ({"kind": "rent"}, "invalid"),
        ({"kind": "late_fee"}, "invalid"),
        ({"kind": "other"}, "note_required"),
        ({"amount": money(0)}, "amount_not_positive"),
    ],
)
def test_only_complete_one_off_charges_are_added(landlord, billed_lease, fields, code):
    response = landlord.client.post(INVOICES, {**charge(billed_lease), **fields}, format="json")

    assert response.status_code == 400
    assert response.json()["errors"][0]["code"] == code


@pytest.mark.django_db
def test_lists_narrow_to_one_lease(landlord, billed_lease, make_unit, make_tenant, make_lease):
    other = make_lease(
        make_unit(billed_lease.unit.building, name="B2"),
        make_tenant(landlord.organisation, full_name="Eric Mugisha"),
    )
    landlord.client.post(PAYMENTS, payment(billed_lease), format="json")
    landlord.client.post(PAYMENTS, payment(other), format="json")

    mine = landlord.client.get(PAYMENTS, {"lease": str(billed_lease.pk)}).json()["results"]
    receipts = landlord.client.get(reverse("receipt-list"), {"lease": str(other.pk)})

    assert [item["lease"] for item in mine] == [str(billed_lease.pk)]
    assert [item["lease"] for item in receipts.json()["results"]] == [str(other.pk)]
