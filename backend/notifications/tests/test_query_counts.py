"""Query counts of the announcements list, measured with three rows: a query made once per
row shows up as a higher count."""

import pytest
from django.urls import reverse

from notifications.models import Announcement

ROWS = 3


@pytest.mark.django_db
def test_announcement_list(landlord, make_building, django_assert_num_queries):
    for number in range(ROWS):
        Announcement.objects.create(
            organisation=landlord.organisation,
            building=make_building(landlord.organisation, name=f"Block {number}"),
            building_name=f"Block {number}",
            title=f"Notice {number}",
            body="Water cut on Saturday.",
        )

    # The membership and the announcements with their buildings.
    with django_assert_num_queries(2):
        response = landlord.client.get(reverse("announcement-list"))

    assert len(response.json()["results"]) == ROWS
