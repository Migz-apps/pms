"""Recording what a repair cost: owners and managers, also offline, posted to the ledger
against the repair's building and unit."""

import pytest
from django.urls import reverse

from audit.models import AuditEvent
from expenses.models import Expense
from expenses.tests.conftest import EXPENSES, cost, offline_cost
from ledger.chart import MONEY_RECEIVED, REPAIR_COSTS
from ledger.models import LedgerLine
from sync.tests.test_push import push


@pytest.mark.django_db
def test_a_repair_cost_is_posted_against_its_building_and_unit(expense, repair):
    saved = Expense.objects.get(pk=expense["id"])
    lines = {
        line.account.code: line
        for line in LedgerLine.objects.select_related("account").filter(
            transaction__source_id=str(saved.pk)
        )
    }

    assert (saved.building, saved.unit) == (repair.building, repair.unit)
    assert lines[REPAIR_COSTS].amount_hundredths == 2_500_000
    assert lines[MONEY_RECEIVED].amount_hundredths == -2_500_000
    for line in lines.values():
        assert (line.building_id, line.unit_id) == (repair.building_id, repair.unit_id)
        assert line.lease_id is None
    event = AuditEvent.objects.get(action="expense.recorded")
    assert event.changes["paid_to"] == [None, "Claude the plumber"]


@pytest.mark.django_db
def test_managers_record_costs_and_staff_cannot(
    landlord, repair, manager, staff, renter, client_for
):
    organisation = landlord.organisation

    assert (
        client_for(manager, organisation).post(EXPENSES, cost(repair), format="json").status_code
        == 201
    )
    assert (
        client_for(staff, organisation).post(EXPENSES, cost(repair), format="json").status_code
        == 403
    )
    assert client_for(staff, organisation).get(EXPENSES).status_code == 403
    assert client_for(renter, organisation).get(EXPENSES).status_code == 404


@pytest.mark.django_db
@pytest.mark.parametrize(
    ("fields", "code"),
    [
        ({"amount": 0}, "amount_not_positive"),
        ({"paid_on": "2099-01-01"}, "date_in_future"),
    ],
)
def test_a_cost_needs_an_amount_and_a_day_already_come(landlord, repair, fields, code):
    response = landlord.client.post(EXPENSES, cost(repair, **fields), format="json")

    assert response.status_code == 400
    assert response.json()["errors"][0]["code"] == code


@pytest.mark.django_db
def test_a_cost_recorded_offline_is_recorded_once(landlord, repair, client_for):
    mutation = offline_cost(repair)
    again = offline_cost(repair, record_id=mutation["record_id"])
    owner = client_for(landlord.owner)

    (first,), (second,) = push(owner, mutation), push(owner, again)

    assert first["status"] == second["status"] == "applied"
    assert first["record_id"] == second["record_id"]
    assert Expense.objects.count() == 1


@pytest.mark.django_db
def test_only_owners_and_managers_receive_costs(landlord, expense, staff, client_for):
    def pulled(user):
        changes = client_for(user).get(reverse("sync-pull"), {"cursor": "0"}).json()["changes"]
        return [row["id"] for row in changes["expenses"]]

    assert pulled(landlord.owner) == [expense["id"]]
    assert pulled(staff) == []


@pytest.mark.django_db
def test_tenants_never_see_costs(expense, renter, landlord, client_for):
    response = client_for(renter).get(
        reverse("my-repair-list"), {"organisation": str(landlord.organisation.pk)}
    )

    assert "25000" not in response.content.decode()
    assert "Claude the plumber" not in response.content.decode()
