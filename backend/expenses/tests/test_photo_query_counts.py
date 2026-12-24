"""Query count of the receipt photo list, measured with three photos."""

import pytest

from expenses.tests.test_expense_photos import PHOTOS, upload

ROWS = 3


@pytest.mark.django_db
def test_receipt_photo_list(landlord, expense, django_assert_num_queries):
    for _ in range(ROWS):
        upload(landlord.client, expense["id"])

    with django_assert_num_queries(2):
        response = landlord.client.get(PHOTOS)

    assert len(response.json()["results"]) == ROWS
