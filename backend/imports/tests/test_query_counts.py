"""Queries of an import grow with its rows by the same amount for every row: nothing done
once per row ever turns into something done once per earlier row."""

import pytest
from django.db import connection
from django.test.utils import CaptureQueriesContext

from imports.tests.conftest import check, money, row

ROWS = 3


def queries_for(client, count, first=1):
    rows = [
        row(number, deposit_paid=money(100_000), balance_owed=money(50_000))
        for number in range(first, first + count)
    ]
    with CaptureQueriesContext(connection) as queries:
        response = check(client, *rows)
    assert response.json()["valid"] is True, response.json()
    return len(queries)


@pytest.mark.django_db
def test_each_row_adds_the_same_number_of_queries(landlord, make_building):
    # The building exists, so every row does the same work.
    make_building(landlord.organisation)

    one = queries_for(landlord.client, 1, first=1)
    some = queries_for(landlord.client, ROWS, first=10)
    twice = queries_for(landlord.client, 2 * ROWS, first=20)

    per_row = (some - one) / (ROWS - 1)
    assert twice - some == per_row * ROWS
