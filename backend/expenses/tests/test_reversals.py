"""Undoing a cost: the same safeguards as other money records. The whole amount, once, with
the reason; owners within 7 days, then only the platform team."""

from datetime import timedelta

import pytest
from django.urls import reverse

from billing import dates
from expenses.models import Expense
from expenses.tests.conftest import EXPENSES
from ledger.chart import REPAIR_COSTS
from ledger.models import LedgerLine, LedgerTransaction


def undo(client, expense_id, reason="Recorded twice."):
    return client.post(EXPENSES, {"reverses": expense_id, "reason": reason}, format="json")


def later(days):
    now = dates.now_ms()
    return lambda: now + int(timedelta(days=days).total_seconds() * 1000)


@pytest.mark.django_db
def test_an_owner_reverses_a_cost_and_the_ledger_shows_both(landlord, expense):
    response = undo(landlord.client, expense["id"])

    assert response.status_code == 201, response.json()
    assert response.json()["reverses"] == expense["id"]
    assert Expense.objects.count() == 2
    reversal = LedgerTransaction.objects.get(kind=LedgerTransaction.Kind.REVERSAL)
    assert reversal.reverses.source_id == expense["id"]
    costs = LedgerLine.objects.filter(account__code=REPAIR_COSTS)
    assert sum(line.amount_hundredths for line in costs) == 0


@pytest.mark.django_db
def test_a_cost_is_reversed_once_and_a_reversal_never(landlord, expense):
    reversal = undo(landlord.client, expense["id"]).json()

    again = undo(landlord.client, expense["id"])
    of_reversal = undo(landlord.client, reversal["id"])

    assert again.json()["errors"][0]["code"] == "already_reversed"
    assert of_reversal.json()["errors"][0]["code"] == "reversal_of_reversal"


@pytest.mark.django_db
def test_a_reason_is_needed(landlord, expense):
    response = undo(landlord.client, expense["id"], reason=" ")

    assert response.json()["errors"][0]["code"] == "reason_required"


@pytest.mark.django_db
def test_only_owners_reverse(landlord, expense, manager, client_for):
    response = undo(client_for(manager, landlord.organisation), expense["id"])

    assert response.status_code == 403
    assert response.json()["code"] == "role_not_allowed"


@pytest.mark.django_db
def test_after_7_days_only_the_platform_team_reverses(
    landlord, expense, make_user, client, monkeypatch
):
    monkeypatch.setattr(dates, "now_ms", later(8))

    assert undo(landlord.client, expense["id"]).json()["errors"][0]["code"] == (
        "reversal_window_passed"
    )

    client.force_login(make_user(landlord=False, is_staff=True, is_superuser=True))
    client.post(
        reverse("admin:expenses_expense_changelist"),
        {"action": "reverse_expenses", "_selected_action": [expense["id"]], "reason": "Asked"},
    )
    assert Expense.objects.filter(reverses_id=expense["id"]).exists()
