from datetime import timedelta

import pytest
from django.urls import reverse
from django.utils import timezone

from properties import address_lookup
from properties.address_lookup import MemoryLookup, without_generic_words
from properties.models import AddressLookup

LOOKUP_URL = reverse("address-lookup")
CHIC = {"label": "CHIC, Nyarugenge", "latitude": "-1.941919", "longitude": "30.058332"}


@pytest.mark.parametrize(
    ("query", "simpler"),
    [
        ("CHIC building, Nyarugenge", "CHIC, Nyarugenge"),
        ("Kigali Heights Building", "Kigali Heights"),
        ("Bâtiment CHIC", "CHIC"),
        ("Inyubako ya CHIC", "ya CHIC"),
        ("KG 7 Ave", "KG 7 Ave"),
        ("Buildings Lane", "Buildings Lane"),
    ],
)
def test_generic_words_are_left_out(query, simpler):
    assert without_generic_words(query) == simpler


@pytest.mark.django_db
def test_nothing_found_tries_again_without_generic_words(landlord, monkeypatch):
    waits = []
    monkeypatch.setattr(address_lookup.time, "sleep", waits.append)
    MemoryLookup.answers["CHIC, Nyarugenge"] = [CHIC]

    response = landlord.client.get(LOOKUP_URL, {"q": "CHIC building, Nyarugenge"})

    assert response.json() == {"results": [CHIC]}
    assert MemoryLookup.calls == ["CHIC building, Nyarugenge", "CHIC, Nyarugenge"]
    # The provider's one-request-a-second rule holds between the two tries.
    assert address_lookup.SECONDS_BETWEEN_CALLS in waits


@pytest.mark.django_db
def test_nothing_found_is_asked_again_after_a_day(landlord):
    landlord.client.get(LOOKUP_URL, {"q": "New mall Gisozi"})
    AddressLookup.objects.update(created_at=timezone.now() - timedelta(days=2))
    MemoryLookup.answers["New mall Gisozi"] = [CHIC]

    response = landlord.client.get(LOOKUP_URL, {"q": "New mall Gisozi"})

    assert response.json() == {"results": [CHIC]}
    assert MemoryLookup.calls == ["New mall Gisozi", "New mall Gisozi"]


@pytest.mark.django_db
def test_a_found_place_is_not_searched_twice(landlord):
    MemoryLookup.answers["CHIC building"] = [CHIC]

    landlord.client.get(LOOKUP_URL, {"q": "CHIC building"})

    assert MemoryLookup.calls == ["CHIC building"]
