import io
import json
from urllib.parse import parse_qs, urlparse

import pytest
from django.urls import reverse

from properties import address_lookup
from properties.address_lookup import MemoryLookup, NominatimLookup
from properties.models import AddressLookup

LOOKUP_URL = reverse("address-lookup")
CHIC = {
    "label": "CHIC, Avenue de la Justice, Nyarugenge",
    "latitude": "-1.941919",
    "longitude": "30.058332",
}


@pytest.mark.django_db
def test_find_returns_matching_places(landlord):
    MemoryLookup.answers["CHIC building"] = [CHIC]

    response = landlord.client.get(LOOKUP_URL, {"q": "  CHIC   building "})

    assert response.status_code == 200, response.content
    assert response.json() == {"results": [CHIC]}


@pytest.mark.django_db
def test_the_same_search_is_answered_from_earlier_results(landlord):
    MemoryLookup.answers["CHIC building"] = [CHIC]

    landlord.client.get(LOOKUP_URL, {"q": "CHIC building"})
    again = landlord.client.get(LOOKUP_URL, {"q": "chic building"})

    assert again.json() == {"results": [CHIC]}
    assert MemoryLookup.calls == ["CHIC building"]
    assert list(AddressLookup.objects.values_list("from_provider", flat=True)) == [True, False]


@pytest.mark.django_db
def test_staff_cannot_search(staff_client):
    assert staff_client.get(LOOKUP_URL, {"q": "CHIC"}).status_code == 403


@pytest.mark.django_db
def test_searches_need_a_few_letters(landlord):
    assert landlord.client.get(LOOKUP_URL, {"q": "ab"}).status_code == 400


@pytest.mark.django_db
def test_the_lookup_can_be_switched_off(landlord, settings):
    settings.ADDRESS_LOOKUP = "off"

    response = landlord.client.get(LOOKUP_URL, {"q": "CHIC building"})

    assert response.status_code == 503
    assert response.json()["code"] == "address_lookup_unavailable"


@pytest.mark.django_db
def test_each_person_has_an_hourly_limit(landlord, monkeypatch):
    monkeypatch.setattr(address_lookup, "LOOKUPS_PER_HOUR", 2)

    codes = [landlord.client.get(LOOKUP_URL, {"q": f"place {n}"}) for n in range(3)]

    assert [response.status_code for response in codes] == [200, 200, 429]
    assert codes[2].json()["code"] == "too_many_address_lookups"
    assert int(codes[2]["Retry-After"]) > 0


@pytest.mark.django_db
def test_a_provider_failure_is_reported_as_unavailable(landlord, monkeypatch):
    def broken(self, query, country_code, language):
        raise OSError("no connection")

    monkeypatch.setattr(MemoryLookup, "search", broken)

    response = landlord.client.get(LOOKUP_URL, {"q": "CHIC building"})

    assert response.status_code == 503


@pytest.mark.django_db
def test_calls_to_the_provider_are_a_second_apart(landlord, monkeypatch):
    waits = []
    monkeypatch.setattr(address_lookup.time, "sleep", waits.append)

    landlord.client.get(LOOKUP_URL, {"q": "first place"})
    landlord.client.get(LOOKUP_URL, {"q": "second place"})

    assert len(waits) == 1
    assert 0 < waits[0] <= address_lookup.SECONDS_BETWEEN_CALLS


def test_nominatim_is_asked_politely_and_answers_are_rounded(settings, monkeypatch):
    settings.ADDRESS_LOOKUP_USER_AGENT = "pms-test"
    sent = {}

    def fake_urlopen(request, timeout):
        sent["url"], sent["agent"] = request.full_url, request.get_header("User-agent")
        rows = [{"display_name": "CHIC", "lat": "-1.9419185", "lon": "30.0583321"}]
        return io.BytesIO(json.dumps(rows).encode())

    monkeypatch.setattr(address_lookup.urllib.request, "urlopen", fake_urlopen)

    results = NominatimLookup().search("CHIC", "RW", "fr")

    params = parse_qs(urlparse(sent["url"]).query)
    assert params["countrycodes"] == ["rw"]
    assert params["accept-language"] == ["fr"]
    assert sent["agent"] == "pms-test"
    assert results == [{"label": "CHIC", "latitude": "-1.941919", "longitude": "30.058332"}]
