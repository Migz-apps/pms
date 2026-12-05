import pytest
from django.urls import reverse
from rest_framework.test import APIClient


@pytest.mark.django_db
def test_countries_are_public():
    response = APIClient().get(reverse("country-list"))

    assert response.status_code == 200
    rwanda = next(country for country in response.json() if country["code"] == "RW")
    assert rwanda == {
        "code": "RW",
        "name": "Rwanda",
        "currency": "RWF",
        "calling_code": "250",
        "trunk_prefix": "0",
        "national_number_length": 9,
        "mobile_prefixes": ["72", "73", "78", "79"],
        "languages": ["rw", "en", "fr"],
        "default_language": "rw",
        "timezone": "Africa/Kigali",
        "date_format": "DD/MM/YYYY",
    }


@pytest.mark.django_db
def test_one_country_by_code():
    response = APIClient().get(reverse("country-detail", args=["RW"]))

    assert response.status_code == 200
    assert response.json()["currency"] == "RWF"


@pytest.mark.django_db
def test_unknown_country_is_not_found():
    response = APIClient().get(reverse("country-detail", args=["ZZ"]))

    assert response.status_code == 404


@pytest.mark.django_db
def test_countries_are_read_only():
    client = APIClient()

    assert client.post(reverse("country-list"), {"code": "KE"}).status_code == 405
    assert client.delete(reverse("country-detail", args=["RW"])).status_code == 405
