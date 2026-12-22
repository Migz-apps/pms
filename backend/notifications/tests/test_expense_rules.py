"""Who hears about money paid out: the other owners and managers, never tenants or staff."""

import pytest

from expenses.tests import conftest as expense_fixtures
from expenses.tests.conftest import EXPENSES, cost
from notifications.kinds import CATEGORY_OF, Category, Kind
from notifications.tests.conftest import inbox, kinds

# A repair the tenant reported, and a staff member.
repair = expense_fixtures.repair
staff = expense_fixtures.staff


@pytest.mark.django_db
def test_a_cost_reaches_the_other_owners_and_managers(
    landlord, manager, staff, repair, renter, client_for
):
    client_for(manager, landlord.organisation).post(EXPENSES, cost(repair), format="json")

    (news,) = inbox(landlord.owner, Kind.EXPENSE_RECORDED)
    assert CATEGORY_OF[news.kind] == Category.MONEY
    assert news.values["amount"] == {"amount": "25000.00", "currency": "RWF"}
    assert news.values["place"] == "Kigali Heights · A1"
    assert (news.target_entity, news.target_id) == ("repair_requests", str(repair.pk))
    assert Kind.EXPENSE_RECORDED not in kinds(manager)
    assert Kind.EXPENSE_RECORDED not in kinds(renter)
    assert Kind.EXPENSE_RECORDED not in kinds(staff)


@pytest.mark.django_db
def test_a_reversed_cost_says_why(landlord, manager, repair):
    expense = landlord.client.post(EXPENSES, cost(repair), format="json").json()
    landlord.client.post(
        EXPENSES, {"reverses": expense["id"], "reason": "Wrong amount."}, format="json"
    )

    reversed_, *_ = inbox(manager, Kind.RECORD_REVERSED)
    assert (reversed_.values["reversed"], reversed_.values["reason"]) == (
        "expense",
        "Wrong amount.",
    )
