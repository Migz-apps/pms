"""Finding coordinates for an address or a well-known building name ("CHIC building").

The provider is chosen by settings.ADDRESS_LOOKUP: "nominatim" (OpenStreetMap's search, the
same map data the app shows), "off", or "memory" (tests). Another provider, such as Google,
is added behind this same switch without changing the app.
"""

import json
import time
import urllib.request
from datetime import timedelta
from decimal import ROUND_HALF_UP, Decimal
from typing import ClassVar
from urllib.parse import urlencode

from django.conf import settings
from django.db import connection, transaction
from django.utils import timezone
from django.utils.translation import gettext_lazy as _
from rest_framework import status
from rest_framework.exceptions import APIException, Throttled

from properties.models import AddressLookup

LOOKUPS_PER_HOUR = 30
MAX_RESULTS = 5
KEEP_RESULTS = timedelta(days=30)
# Nominatim's usage policy allows one request per second for the whole app.
SECONDS_BETWEEN_CALLS = 1.0
PROVIDER_TIMEOUT_SECONDS = 10
# Any fixed number: serialises calls to the provider across server processes.
_PROVIDER_LOCK = 7_301_001
_SIX_PLACES = Decimal("0.000001")


class LookupUnavailable(APIException):
    status_code = status.HTTP_503_SERVICE_UNAVAILABLE
    default_code = "address_lookup_unavailable"
    default_detail = _("Finding addresses is not available right now. Enter the address only.")


class TooManyLookups(Throttled):
    default_code = "too_many_address_lookups"
    default_detail = _("Too many searches. Try again later.")


def _coordinate(value):
    return str(Decimal(str(value)).quantize(_SIX_PLACES, rounding=ROUND_HALF_UP))


class NominatimLookup:
    """OpenStreetMap's public search. Its policy: one request per second, a User-Agent
    naming the app, answers cached, and a way to stop using it without an app update
    (ADDRESS_LOOKUP=off). With many users, production runs its own copy instead."""

    URL = "https://nominatim.openstreetmap.org/search"

    def search(self, query, country_code, language):
        params = urlencode(
            {
                "q": query,
                "format": "jsonv2",
                "limit": MAX_RESULTS,
                "countrycodes": country_code.lower(),
                "accept-language": language,
            }
        )
        request = urllib.request.Request(  # noqa: S310 (fixed https address)
            f"{self.URL}?{params}", headers={"User-Agent": settings.ADDRESS_LOOKUP_USER_AGENT}
        )
        with urllib.request.urlopen(request, timeout=PROVIDER_TIMEOUT_SECONDS) as response:  # noqa: S310
            rows = json.load(response)
        return [
            {
                "label": row["display_name"],
                "latitude": _coordinate(row["lat"]),
                "longitude": _coordinate(row["lon"]),
            }
            for row in rows
        ]


class MemoryLookup:
    """Tests only: answers from `answers` ({query: results}) and records each call."""

    answers: ClassVar[dict] = {}
    calls: ClassVar[list] = []

    def search(self, query, country_code, language):
        self.calls.append(query)
        return self.answers.get(query, [])


PROVIDERS = {"nominatim": NominatimLookup, "memory": MemoryLookup}


def find(user, query, country_code, language):
    """Up to MAX_RESULTS places matching `query` in the country, as
    [{"label", "latitude", "longitude"}]."""
    provider = PROVIDERS.get(settings.ADDRESS_LOOKUP)
    if provider is None:
        raise LookupUnavailable
    now = timezone.now()
    recent = AddressLookup.objects.filter(user=user, created_at__gt=now - timedelta(hours=1))
    if recent.count() >= LOOKUPS_PER_HOUR:
        oldest = recent.order_by("created_at").first().created_at
        raise TooManyLookups(wait=max(1, int((oldest + timedelta(hours=1) - now).total_seconds())))

    query = " ".join(query.split())
    key = f"{country_code}:{language}:{query.lower()}"[:300]
    cached = (
        AddressLookup.objects.filter(query_key=key, created_at__gt=now - KEEP_RESULTS)
        .order_by("-created_at")
        .first()
    )
    if cached is not None:
        AddressLookup.objects.create(
            user=user, query_key=key, results=cached.results, from_provider=False
        )
        return cached.results

    with transaction.atomic():
        _wait_for_turn()
        try:
            results = provider().search(query, country_code, language)
        except (OSError, ValueError, KeyError):
            raise LookupUnavailable from None
        AddressLookup.objects.create(user=user, query_key=key, results=results)
        AddressLookup.objects.filter(created_at__lt=now - KEEP_RESULTS).delete()
    return results


def _wait_for_turn():
    """Holds a database lock until the transaction ends, and waits until a second has passed
    since the provider was last called, by any server process."""
    with connection.cursor() as cursor:
        cursor.execute("SELECT pg_advisory_xact_lock(%s)", [_PROVIDER_LOCK])
    last = (
        AddressLookup.objects.filter(from_provider=True)
        .order_by("-created_at")
        .values_list("created_at", flat=True)
        .first()
    )
    if last is not None:
        waited = (timezone.now() - last).total_seconds()
        if waited < SECONDS_BETWEEN_CALLS:
            time.sleep(SECONDS_BETWEEN_CALLS - waited)
