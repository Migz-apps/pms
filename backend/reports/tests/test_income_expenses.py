"""The income and expenses of a period, summed from the ledger: charges by kind, money in,
money out by category, for every building or one."""

import pytest
from django.urls import reverse

from reports.tests.conftest import INCOME_EXPENSES, JANUARY, charge, pay, spend


def amounts(rows):
    return {row["name"]: row["amount"]["amount"] for row in rows}


@pytest.mark.django_db
def test_income_leaves_out_deposits_and_opening_balances(landlord, january):
    report = landlord.client.get(INCOME_EXPENSES, JANUARY).json()

    assert amounts(report["charged"]) == {
        "rent": "150000.00",
        "service_charge": "20000.00",
        "deposit_deductions": "50000.00",
    }
    assert report["charged_total"]["amount"] == "220000.00"
    assert report["received"]["amount"] == "100000.00"
    assert amounts(report["paid_out"]) == {"cleaning": "10000.00", "staff": "80000.00"}
    assert report["paid_out_total"]["amount"] == "90000.00"
    assert report["net"]["amount"] == "10000.00"
    assert report["building"] is None


@pytest.mark.django_db
def test_one_building_leaves_out_costs_of_every_building(landlord, january):
    params = {**JANUARY, "building": str(january.unit.building_id)}

    report = landlord.client.get(INCOME_EXPENSES, params).json()

    assert amounts(report["paid_out"]) == {"cleaning": "10000.00"}
    assert report["received"]["amount"] == "100000.00"
    assert report["building"] == str(january.unit.building_id)


@pytest.mark.django_db
def test_other_buildings_are_left_out(landlord, january, make_building):
    other = make_building(landlord.organisation, name="Remera Flats")

    report = landlord.client.get(INCOME_EXPENSES, {**JANUARY, "building": str(other.pk)}).json()

    assert (report["charged"], report["paid_out"]) == ([], [])
    assert report["net"]["amount"] == "0.00"


@pytest.mark.django_db
def test_reversals_take_their_amounts_back(landlord, billed_lease):
    paid = pay(landlord.client, billed_lease, 60_000)
    spent = spend(landlord.client, "insurance", 5_000)
    landlord.client.post(
        reverse("reversal-list"), {"payment": paid, "reason": "Recorded twice"}, format="json"
    )
    landlord.client.post(
        reverse("expense-list"), {"reverses": spent, "reason": "Wrong amount"}, format="json"
    )

    report = landlord.client.get(INCOME_EXPENSES, JANUARY).json()

    assert report["received"]["amount"] == "0.00"
    assert report["paid_out"] == []


@pytest.mark.django_db
def test_a_period_counts_only_its_own_days(landlord, january):
    charge(landlord.client, january, "utilities", 7_000)

    report = landlord.client.get(INCOME_EXPENSES, {"from": "2027-01-07", "to": "2027-01-31"})

    assert report.json()["charged"] == []


@pytest.mark.django_db
@pytest.mark.parametrize(
    ("params", "code"),
    [
        ({"from": "2027-01-31", "to": "2027-01-01"}, "period_reversed"),
        ({"from": "2026-01-01", "to": "2027-01-02"}, "period_too_long"),
        ({"from": "2027-01-01"}, "invalid"),
        ({**JANUARY, "building": "not-an-id"}, "does_not_exist"),
    ],
)
def test_a_period_must_make_sense(landlord, params, code):
    response = landlord.client.get(INCOME_EXPENSES, params)

    assert response.status_code == 400
    assert response.json()["errors"][0]["code"] == code


@pytest.mark.django_db
def test_another_organisations_building_is_refused(landlord, make_organisation, make_building):
    elsewhere = make_building(make_organisation()[0])

    response = landlord.client.get(INCOME_EXPENSES, {**JANUARY, "building": str(elsewhere.pk)})

    assert response.json()["errors"][0]["code"] == "does_not_exist"


@pytest.mark.django_db
def test_staff_see_no_reports(staff_client):
    assert staff_client.get(INCOME_EXPENSES, JANUARY).status_code == 403
