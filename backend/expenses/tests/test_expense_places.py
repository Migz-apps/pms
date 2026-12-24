"""Expenses that are not repair costs: a category, and a building, a unit or every building.
Each category is posted to its own ledger account."""

import uuid

import pytest

from expenses.models import Expense
from expenses.tests.conftest import EXPENSES, PAID_ON
from ledger.chart import EXPENSE_ACCOUNTS, MONEY_RECEIVED, STAFF_COSTS
from ledger.models import LedgerLine
from sync.tests.test_push import change, push
from tenancies.tests.conftest import money


def paid_out(category="staff", amount=80_000, **fields):
    return {
        "category": category,
        "amount": money(amount),
        "paid_on": PAID_ON,
        "method": "cash",
        "paid_to": "Jean the caretaker",
        **fields,
    }


def ledger_lines(expense_id):
    return {
        line.account.code: line
        for line in LedgerLine.objects.select_related("account").filter(
            transaction__source_id=expense_id
        )
    }


@pytest.mark.django_db
def test_a_cost_of_every_building_has_no_building(landlord):
    response = landlord.client.post(EXPENSES, paid_out(), format="json")

    assert response.status_code == 201, response.json()
    saved = Expense.objects.get(pk=response.json()["id"])
    assert (saved.building, saved.unit, saved.repair) == (None, None, None)
    lines = ledger_lines(str(saved.pk))
    assert lines[STAFF_COSTS].amount_hundredths == 8_000_000
    assert lines[MONEY_RECEIVED].amount_hundredths == -8_000_000
    assert lines[STAFF_COSTS].building_id is None


@pytest.mark.django_db
def test_a_cost_of_a_unit_is_posted_against_it(landlord, unit):
    body = paid_out("cleaning", building=str(unit.building_id), unit=str(unit.pk))

    response = landlord.client.post(EXPENSES, body, format="json")

    assert response.status_code == 201, response.json()
    line = ledger_lines(response.json()["id"])["cleaning_costs"]
    assert (line.building_id, line.unit_id) == (unit.building_id, unit.pk)


@pytest.mark.django_db
@pytest.mark.parametrize("category", sorted(EXPENSE_ACCOUNTS))
def test_every_category_has_its_own_account(landlord, category):
    response = landlord.client.post(EXPENSES, paid_out(category), format="json")

    assert response.status_code == 201, response.json()
    assert EXPENSE_ACCOUNTS[category] in ledger_lines(response.json()["id"])


@pytest.mark.django_db
def test_a_unit_must_be_of_the_building(landlord, unit, make_building):
    other = make_building(landlord.organisation, name="Remera Flats")

    for building in (None, other):
        body = paid_out(unit=str(unit.pk))
        if building is not None:
            body["building"] = str(building.pk)
        response = landlord.client.post(EXPENSES, body, format="json")

        assert response.status_code == 400
        assert response.json()["errors"][0]["code"] == "unit_not_in_building"


@pytest.mark.django_db
def test_a_building_of_another_organisation_is_refused(landlord, make_organisation, make_building):
    elsewhere = make_building(make_organisation()[0])

    response = landlord.client.post(EXPENSES, paid_out(building=str(elsewhere.pk)), format="json")

    assert response.status_code == 400
    assert response.json()["errors"][0]["field"] == "building"


@pytest.mark.django_db
def test_a_repair_cost_stays_in_the_repairs_category(landlord, repair):
    body = paid_out("staff", repair=str(repair.pk))

    saved = Expense.objects.get(pk=landlord.client.post(EXPENSES, body, format="json").json()["id"])

    assert (saved.category, saved.building, saved.unit) == ("repairs", repair.building, repair.unit)


@pytest.mark.django_db
def test_a_cost_of_a_building_is_recorded_offline(landlord, unit, client_for):
    values = paid_out("security", building=str(unit.building_id))
    mutation = change(
        "expenses",
        "create",
        uuid.uuid4(),
        fields={name: {"value": value} for name, value in values.items()},
        organisation=landlord.organisation.pk,
    )

    (result,) = push(client_for(landlord.owner), mutation)

    assert result["status"] == "applied", result
    saved = Expense.objects.get()
    assert (saved.category, saved.building_id) == ("security", unit.building_id)


@pytest.mark.django_db
def test_the_list_narrows_by_building_category_and_days(landlord, unit):
    landlord.client.post(EXPENSES, paid_out(), format="json")
    landlord.client.post(
        EXPENSES, paid_out("cleaning", building=str(unit.building_id)), format="json"
    )
    landlord.client.post(EXPENSES, paid_out(paid_on="2026-11-02"), format="json")

    def count(**params):
        return len(landlord.client.get(EXPENSES, params).json()["results"])

    assert count(building=str(unit.building_id)) == 1
    assert count(category="staff") == 2
    assert count(**{"from": "2026-12-01", "to": "2026-12-31"}) == 2
    assert landlord.client.get(EXPENSES, {"from": "soon"}).status_code == 400
