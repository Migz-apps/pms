"""Query count of the expense list, measured with three costs: a query made once per row
shows up as a higher count."""

import pytest

from expenses.tests.conftest import EXPENSES, cost

ROWS = 3


@pytest.mark.django_db
def test_expense_list(landlord, repair, django_assert_num_queries):
    for amount in range(1, ROWS + 1):
        landlord.client.post(EXPENSES, cost(repair, amount=amount * 1000), format="json")

    with django_assert_num_queries(3):
        response = landlord.client.get(EXPENSES)

    assert len(response.json()["results"]) == ROWS
