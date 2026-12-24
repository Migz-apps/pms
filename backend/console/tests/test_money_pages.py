"""Earnings, payments and charges in the console, and reversals after the owner's 7 days."""

import datetime

import pytest
from django.urls import reverse

from audit import actions
from audit.models import AuditEvent
from billing.models import Invoice, Payment, Reversal
from billing.tests import conftest as billing_fixtures
from console.figures import earnings
from console.models import PlatformRole
from console.tests.conftest import console_client
from expenses.models import Expense
from ledger.tests.conftest import post_deposit
from reports.tests.conftest import pay, spend
from tenancies.models import DepositEntry

# The organisation, property, tenancy and billing fixtures; billing runs on 6 January 2027.
make_user = billing_fixtures.make_user
make_organisation = billing_fixtures.make_organisation
add_member = billing_fixtures.add_member
client_for = billing_fixtures.client_for
landlord = billing_fixtures.landlord
make_building = billing_fixtures.make_building
make_unit = billing_fixtures.make_unit
make_tenant = billing_fixtures.make_tenant
make_lease = billing_fixtures.make_lease
unit = billing_fixtures.unit
tenant = billing_fixtures.tenant
billed_lease = billing_fixtures.billed_lease
billing_day = billing_fixtures.billing_day

pytestmark = pytest.mark.django_db
REASON = {"reason": "Recorded on the wrong lease, confirmed by the owner"}


@pytest.fixture
def owner_console(make_member):
    return console_client(make_member(role=PlatformRole.OWNER))


@pytest.fixture
def payment(landlord, billed_lease):
    return Payment.objects.get(pk=pay(landlord.client, billed_lease, 50_000))


def reverse_url(name, record):
    return reverse(name, args=[record.pk])


def test_rent_recorded_counts_per_month_without_reversed_payments(
    landlord, billed_lease, owner_console
):
    pay(landlord.client, billed_lease, 50_000)
    wrong = Payment.objects.get(pk=pay(landlord.client, billed_lease, 20_000))
    owner_console.post(reverse_url("console-reverse-payment", wrong), REASON)

    figures = earnings(datetime.date(2027, 1, 31))

    january = figures["months"][-1]
    assert january["month"] == "2027-01"
    assert january["landlords_recording"] == 1
    assert january["currencies"] == [
        {
            "total": {"amount": "50000.00", "currency": "RWF"},
            "payments": 1,
            "by_method": {"cash": {"amount": "50000.00", "currency": "RWF"}},
        }
    ]
    assert figures["platform_fees"] is None


def test_owners_reverse_a_payment_with_a_reason(payment, owner_console, make_member):
    support = console_client(make_member(role=PlatformRole.SUPPORT))
    url = reverse_url("console-reverse-payment", payment)

    assert support.post(url, REASON).status_code == 403
    assert owner_console.post(url, {}).status_code == 400
    assert owner_console.post(url, REASON).status_code == 204
    assert Reversal.objects.get(payment=payment).reason == REASON["reason"]
    assert AuditEvent.objects.filter(action=actions.PAYMENT_REVERSED).count() == 1
    assert owner_console.post(url, REASON).status_code == 400


def test_owners_reverse_a_charge(billed_lease, owner_console):
    rent = Invoice.objects.get(lease=billed_lease, kind="rent")

    response = owner_console.post(reverse_url("console-reverse-charge", rent), REASON)

    assert response.status_code == 204
    assert Reversal.objects.filter(invoice=rent).exists()


def test_owners_reverse_a_deposit_entry(billed_lease, owner_console):
    post_deposit(billed_lease)
    entry = DepositEntry.objects.get(lease=billed_lease)

    response = owner_console.post(reverse_url("console-reverse-deposit", entry), REASON)

    assert response.status_code == 204
    assert DepositEntry.objects.filter(reverses=entry).exists()


def test_owners_reverse_an_expense(landlord, unit, owner_console):
    expense_id = spend(landlord.client, "cleaning", 10_000, building=str(unit.building_id))
    expense = Expense.objects.get(pk=expense_id)

    response = owner_console.post(reverse_url("console-reverse-expense", expense), REASON)

    assert response.status_code == 204
    assert Expense.objects.filter(reverses=expense).exists()


def test_a_payment_is_found_by_its_receipt_number_and_opened(payment, owner_console):
    number = payment.receipt.number

    found = owner_console.get(reverse("console-search"), {"q": number.lower()}).json()
    page = owner_console.get(reverse("console-payment", args=[payment.pk])).json()

    assert [item["id"] for item in found["payments"]] == [str(payment.pk)]
    assert page["receipt"] == number
    assert page["lease"]["tenant"] == payment.lease.tenant.full_name
    assert page["reversal"] is None


def test_a_charge_is_found_by_its_number(billed_lease, owner_console):
    rent = Invoice.objects.get(lease=billed_lease, kind="rent")

    found = owner_console.get(reverse("console-search"), {"q": rent.number}).json()

    assert [item["number"] for item in found["charges"]] == [rent.number]


def test_a_lease_page_lists_its_deposit_entries(billed_lease, owner_console):
    post_deposit(billed_lease)

    page = owner_console.get(reverse("console-lease", args=[billed_lease.pk])).json()

    assert [entry["kind"] for entry in page["deposit_entries"]] == ["received"]
