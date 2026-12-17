"""The schedule and allocation rules, checked against the cases the app's tests read too
(schedule_cases.json, allocation_cases.json), so the server and the phone agree."""

import datetime
import itertools
import json
from pathlib import Path

import pytest

from billing import allocation, schedule
from core.money import Money

CASES = Path(__file__).parent
SCHEDULE = json.loads((CASES / "schedule_cases.json").read_text(encoding="utf-8"))
ALLOCATION = json.loads((CASES / "allocation_cases.json").read_text(encoding="utf-8"))


def day(text):
    return None if text is None else datetime.date.fromisoformat(text)


def rwf(text):
    return Money.parse(text, "RWF")


def named(cases):
    return pytest.mark.parametrize("case", cases, ids=[case["name"] for case in cases])


@named(SCHEDULE["periods"])
def test_periods(case):
    found = schedule.periods(
        rent=rwf(case["rent"]),
        months=case["months"],
        due_day=case["due_day"],
        start=day(case["start"]),
        last_day=day(case["last_day"]),
    )

    expected = [
        schedule.Period(day(start), day(end), rwf(amount)) for start, end, amount in case["expect"]
    ]
    assert list(itertools.islice(found, case["take"])) == expected


@named(SCHEDULE["billing_start"])
def test_billing_start(case):
    found = schedule.billing_start(day(case["start"]), day(case["recorded"]), case["due_day"])

    assert found == day(case["expect"])


@named(SCHEDULE["unused_part"])
def test_unused_part(case):
    found = schedule.unused_part(
        rwf(case["amount"]), day(case["start"]), day(case["end"]), day(case["last_day"])
    )

    assert found == rwf(case["expect"])


def charge(item):
    return allocation.Charge(
        id=item["id"],
        kind=item["kind"],
        due_date=day(item["due"]),
        amount=rwf(item["amount"]),
        created_at=datetime.datetime(2027, 1, 1, tzinfo=datetime.UTC)
        + datetime.timedelta(minutes=item["order"]),
        credits=item.get("credits"),
    )


@named(ALLOCATION)
def test_allocation(case):
    found = allocation.position(
        [charge(item) for item in case["charges"]],
        [rwf(amount) for amount in case["payments"]],
        "RWF",
    )

    expected = case["expect"]
    assert {item.charge.id: item.paid for item in found.charges} == {
        key: rwf(value) for key, value in expected["paid"].items()
    }
    assert found.balance == rwf(expected["balance"])
    assert found.arrears(day(case["today"])) == (
        rwf(expected["arrears"]),
        day(expected["oldest_late"]),
    )


def test_a_due_date_is_the_start_of_its_period():
    period = schedule.Period(datetime.date(2027, 4, 5), datetime.date(2027, 5, 4), rwf("1.00"))

    assert period.due == datetime.date(2027, 4, 5)
