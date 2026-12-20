"""Rent and lease reminders, run day by day on a simulated calendar.

The lease of `billed_lease` owes RWF 150,000 due on Tuesday 5 January 2027.
"""

import datetime

import pytest
from django.core.management import call_command
from django.urls import reverse

from notifications import reminders
from notifications.kinds import Kind
from notifications.tests.conftest import DAY, inbox, money
from organisations.services import managers_of


def run(lease, day):
    return reminders.remind(lease, day, managers_of(lease.organisation_id))


def days_reminded(user, kind, lease, last_day):
    """Run every day from the due date to `last_day` days after; the days late a reminder
    of `kind` reached `user`."""
    reached = []
    for offset in range(last_day + 1):
        before = len(inbox(user, kind))
        run(lease, DAY + datetime.timedelta(days=offset))
        if len(inbox(user, kind)) > before:
            reached.append(offset)
    return reached


def pay(client, lease, amount):
    body = {
        "lease": str(lease.pk),
        "amount": money(amount),
        "paid_on": "2027-01-06",
        "method": "cash",
    }
    assert client.post(reverse("payment-list"), body, format="json").status_code == 201


@pytest.mark.django_db
def test_the_tenant_is_reminded_on_the_due_date(renter, billed_lease):
    run(billed_lease, DAY)

    (due,) = inbox(renter, Kind.RENT_DUE)
    assert (due.values["amount"], due.values["due_date"]) == (money(150_000), "2027-01-05")


@pytest.mark.django_db
def test_nothing_is_sent_once_it_is_paid(renter, landlord, billed_lease):
    pay(landlord.client, billed_lease, 150_000)

    for offset in range(40):
        run(billed_lease, DAY + datetime.timedelta(days=offset))

    assert [n.kind for n in inbox(renter)] == [Kind.CHARGE_ISSUED, Kind.PAYMENT_RECORDED]
    assert inbox(landlord.owner) == []


@pytest.mark.django_db
def test_late_rent_every_three_days_for_a_month_then_weekly(renter, billed_lease):
    reached = days_reminded(renter, Kind.RENT_LATE, billed_lease, 50)

    assert reached == [3, 6, 9, 12, 15, 18, 21, 24, 27, 30, 37, 44]


@pytest.mark.django_db
def test_each_weekly_reminder_is_also_told_to_owners_and_managers(
    renter, manager, landlord, billed_lease
):
    reached = days_reminded(manager, Kind.TENANT_REMINDED, billed_lease, 50)

    assert reached == [37, 44]
    told = inbox(landlord.owner, Kind.TENANT_REMINDED)[0]
    assert (told.values["tenant_name"], told.values["since"]) == ("Aline Uwase", "2027-01-05")


@pytest.mark.django_db
def test_owners_and_managers_hear_once_that_the_tenant_became_late(renter, manager, billed_lease):
    assert days_reminded(manager, Kind.TENANT_LATE, billed_lease, 20) == [1]


@pytest.mark.django_db
def test_part_paid_rent_is_still_reminded_for_what_is_left(renter, landlord, billed_lease):
    pay(landlord.client, billed_lease, 100_000)

    run(billed_lease, DAY + datetime.timedelta(days=3))

    (late,) = inbox(renter, Kind.RENT_LATE)
    assert late.values["amount"] == money(50_000)


@pytest.mark.django_db
def test_a_missed_day_is_caught_up_and_a_second_run_sends_nothing_twice(renter, billed_lease):
    run(billed_lease, DAY + datetime.timedelta(days=5))
    run(billed_lease, DAY + datetime.timedelta(days=5))

    assert len(inbox(renter, Kind.RENT_LATE)) == 1


@pytest.mark.django_db
def test_without_an_account_the_tenant_gets_nothing_and_nobody_hears_they_were_reminded(
    manager, billed_lease
):
    for offset in range(45):
        run(billed_lease, DAY + datetime.timedelta(days=offset))

    assert [n.kind for n in inbox(manager)] == [Kind.TENANT_LATE]


@pytest.mark.django_db
def test_owners_are_reminded_of_the_lease_end_and_the_notice_deadline_once(
    landlord, unit, tenant, make_lease
):
    lease = make_lease(unit, tenant, end_date=datetime.date(2027, 3, 31), notice_days=30)

    for offset in range(90):
        run(lease, datetime.date(2027, 1, 1) + datetime.timedelta(days=offset))

    told = [(n.values["reminder"], n.values["date"]) for n in inbox(landlord.owner)]
    assert told == [("notice_deadline", "2027-03-01"), ("ending", "2027-03-31")]
    assert inbox(landlord.owner)[0].created_at <= inbox(landlord.owner)[1].created_at


@pytest.mark.django_db
def test_the_daily_command_sends_what_is_due(renter, billed_lease, capsys):
    call_command("send_reminders")

    assert "Made" in capsys.readouterr().out
    # The billing day of these tests is 6 January: nothing is late for 3 days yet.
    assert inbox(renter, Kind.RENT_LATE) == []
