"""Rent invoices issued ahead of their due dates, once each, and credits for the days after a
lease ended early."""

import datetime

import pytest
from django.urls import reverse

from billing import dates
from billing.models import Invoice, Reversal
from billing.tests.conftest import DAY, bill, rwf
from ledger.balances import balances
from tenancies.tests.conftest import money


def date(text):
    return datetime.date.fromisoformat(text)


@pytest.fixture
def new_lease(unit, tenant, make_lease):
    """Starts on 10 March 2027, between due days (the 5th)."""
    start = date("2027-03-10")
    return make_lease(unit, tenant, start_date=start, billing_starts_on=start)


@pytest.mark.django_db
def test_rent_is_issued_fifteen_days_before_it_is_due(new_lease):
    assert bill(new_lease, date("2027-02-22")) == []

    (first,) = bill(new_lease, date("2027-02-23"))

    assert (first.kind, first.number) == ("rent", "INV-2027-000001")
    assert (first.due_date, first.period_start, first.period_end) == (
        date("2027-03-10"),
        date("2027-03-10"),
        date("2027-04-04"),
    )
    assert first.amount == rwf("125806.45")
    assert first.issue_date == date("2027-02-23")
    assert first.recorded_by is None


@pytest.mark.django_db
def test_billing_again_issues_nothing_twice(new_lease):
    bill(new_lease, date("2027-04-25"))

    assert bill(new_lease, date("2027-04-25")) == []
    assert list(Invoice.objects.values_list("number", "due_date")) == [
        ("INV-2027-000001", date("2027-03-10")),
        ("INV-2027-000002", date("2027-04-05")),
        ("INV-2027-000003", date("2027-05-05")),
    ]


@pytest.mark.django_db
def test_issued_rent_is_owed_in_the_ledger(billed_lease):
    (row,) = balances(billed_lease.organisation, "tenant")

    assert row["owed"] == rwf(150_000).hundredths


@pytest.mark.django_db
def test_a_reversed_rent_period_is_never_issued_again(billed_lease):
    january = Invoice.objects.get()
    Reversal.objects.create(
        organisation=billed_lease.organisation,
        invoice=january,
        reason="Not let in January",
        reversed_on=DAY,
    )

    issued = bill(billed_lease, date("2027-01-21"))

    assert [invoice.due_date for invoice in issued] == [date("2027-02-05")]


@pytest.mark.django_db
def test_a_lease_ended_early_gets_the_unused_days_back(billed_lease):
    bill(billed_lease, date("2027-04-01"))
    billed_lease.ended_on = date("2027-04-14")
    billed_lease.save()

    (credit,) = bill(billed_lease, date("2027-04-15"))

    april = Invoice.objects.get(kind="rent", due_date=date("2027-04-05"))
    assert credit.credits == april
    assert (credit.kind, credit.number, credit.amount) == (
        "credit",
        "CRN-2027-000001",
        rwf(100_000),
    )
    assert (credit.period_start, credit.period_end) == (date("2027-04-15"), date("2027-05-04"))
    assert bill(billed_lease, date("2027-04-16")) == []


@pytest.mark.django_db
def test_a_known_end_date_charges_only_the_days_the_lease_lasts(unit, tenant, make_lease):
    lease = make_lease(
        unit, tenant, start_date=DAY, billing_starts_on=DAY, end_date=date("2027-02-20")
    )

    issued = bill(lease, date("2027-03-01"))

    assert [(invoice.due_date, invoice.amount) for invoice in issued] == [
        (date("2027-01-05"), rwf(150_000)),
        (date("2027-02-05"), rwf("85714.29")),
    ]


@pytest.mark.django_db
def test_a_new_lease_is_billed_as_soon_as_it_is_saved(
    landlord, unit, tenant, django_capture_on_commit_callbacks
):
    today = dates.today()
    with django_capture_on_commit_callbacks(execute=True):
        response = landlord.client.post(
            reverse("lease-list"),
            {
                "unit": str(unit.pk),
                "tenant": str(tenant.pk),
                "start_date": today.isoformat(),
                "rent": money(150_000),
                "rent_period_months": 1,
                "due_day": 5,
            },
            format="json",
        )

    assert response.status_code == 201, response.json()
    assert response.json()["billing_starts_on"] == today.isoformat()
    assert Invoice.objects.filter(kind="rent", due_date=today).exists()


@pytest.mark.django_db
def test_a_running_lease_is_billed_from_its_next_due_day(landlord, unit, tenant):
    today = dates.today()
    response = landlord.client.post(
        reverse("lease-list"),
        {
            "unit": str(unit.pk),
            "tenant": str(tenant.pk),
            "start_date": "2025-06-01",
            "rent": money(150_000),
            "rent_period_months": 1,
            "due_day": 5,
        },
        format="json",
    )

    start = date(response.json()["billing_starts_on"])
    assert start.day == 5
    assert today <= start < today + datetime.timedelta(days=32)


@pytest.mark.django_db
def test_a_lease_with_invoices_is_ended_not_deleted(landlord, billed_lease):
    response = landlord.client.delete(reverse("lease-detail", args=[billed_lease.pk]))

    assert response.status_code == 400
    assert response.json()["errors"][0]["code"] == "has_history"
