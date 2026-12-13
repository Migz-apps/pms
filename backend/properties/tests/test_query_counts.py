"""Query counts of list endpoints, measured with three rows: a query made once per row
shows up as a higher count, so a slow pattern fails here before it reaches users."""

import pytest
from django.urls import reverse

from properties.models import PropertyPhoto

ROWS = 3


@pytest.fixture
def building_with_three(landlord, make_building, make_floor, make_unit):
    """Three buildings; the first with three floors, units and photos."""
    buildings = [make_building(landlord.organisation, name=f"Block {n}") for n in range(ROWS)]
    first = buildings[0]
    for number in range(ROWS):
        make_floor(first, level=number, name=f"Floor {number}")
        make_unit(first, name=f"A{number}")
        PropertyPhoto.objects.create(
            organisation=landlord.organisation,
            building=first,
            image="photo.jpg",
            thumbnail="thumbnail.jpg",
            width=1600,
            height=1200,
            position=number,
        )
    return first


@pytest.mark.django_db
@pytest.mark.parametrize("name", ["building", "floor", "unit", "property-photo"])
def test_property_lists(name, landlord, building_with_three, django_assert_num_queries):
    with django_assert_num_queries(2):
        response = landlord.client.get(reverse(f"{name}-list"))

    assert len(response.json()["results"]) == ROWS
