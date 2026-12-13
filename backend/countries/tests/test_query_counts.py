"""Query counts of list endpoints, measured with three rows: a query made once per row
shows up as a higher count, so a slow pattern fails here before it reaches users."""

import pytest
from django.urls import reverse
from rest_framework.test import APIClient

from countries.models import Country


def add_country(code, name):
    return Country.objects.create(
        code=code,
        name=name,
        currency="KES",
        calling_code="254",
        trunk_prefix="0",
        national_number_length=9,
        mobile_prefixes=["7"],
        languages=["en"],
        default_language="en",
        timezone="Africa/Nairobi",
    )


@pytest.mark.django_db
def test_countries_list(django_assert_num_queries):
    add_country("KE", "Kenya")
    add_country("UG", "Uganda")
    assert Country.objects.count() == 3

    # Signed out, as phones ask before anyone signs in.
    with django_assert_num_queries(1):
        response = APIClient().get(reverse("country-list"))

    assert response.status_code == 200
