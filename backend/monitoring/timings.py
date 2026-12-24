"""How long API requests take: hourly totals per endpoint (EndpointHour) and each slow request
on its own (SlowRequest)."""

import bisect
import re

from django.db import connections
from django.utils import timezone

from monitoring.models import SlowRequest
from monitoring.recording import MONITORING_DB, never_fails

API_PREFIX = "/api/"
# Upper bounds of the time bands, in milliseconds; one more band holds everything slower.
TIME_BANDS_MS = (50, 100, 250, 500, 1000, 2500, 5000)
SLOW_MS = 1000
SERVER_ERROR = 500
ROUTE_LIMIT = 200

# "(?P<pk>[^/.]+)" -> "<pk>", "<uuid:pk>" -> "<pk>"; the regex anchors go.
_NAMED_GROUP = re.compile(r"\(\?P<(\w+)>[^)]*\)")
_CONVERTER = re.compile(r"<\w+:(\w+)>")

UPSERT_HOUR = """
INSERT INTO monitoring_endpointhour AS h
    (hour, method, route, requests, total_ms, max_ms, server_errors, bands)
VALUES (%(hour)s, %(method)s, %(route)s, 1, %(ms)s, %(ms)s, %(server_errors)s, %(bands)s)
ON CONFLICT (hour, method, route) DO UPDATE SET
    requests = h.requests + 1,
    total_ms = h.total_ms + EXCLUDED.total_ms,
    max_ms = GREATEST(h.max_ms, EXCLUDED.max_ms),
    server_errors = h.server_errors + EXCLUDED.server_errors,
    bands = ARRAY(
        SELECT old + new
        FROM unnest(h.bands, EXCLUDED.bands) WITH ORDINALITY AS added(old, new, position)
        ORDER BY position
    )
"""


def readable_route(route):
    route = _NAMED_GROUP.sub(r"<\1>", route)
    route = _CONVERTER.sub(r"<\1>", route)
    return "/" + route.replace("^", "").replace("$", "").lstrip("/")


def band_of(ms):
    return bisect.bisect_left(TIME_BANDS_MS, ms)


def bands_with(ms):
    bands = [0] * (len(TIME_BANDS_MS) + 1)
    bands[band_of(ms)] = 1
    return bands


def percentile(bands, fraction):
    """The upper bound (ms) of the band holding that fraction of the requests; None when it
    falls in the last band (slower than the last bound) or there are no requests."""
    total = sum(bands)
    if not total:
        return None
    needed = fraction * total
    seen = 0
    for index, count in enumerate(bands):
        seen += count
        if seen >= needed:
            return TIME_BANDS_MS[index] if index < len(TIME_BANDS_MS) else None
    return None


@never_fails
def record(method, route, status, ms, *, request_id="", user_id=None):
    now = timezone.now()
    route = route[:ROUTE_LIMIT]
    with connections[MONITORING_DB].cursor() as cursor:
        cursor.execute(
            UPSERT_HOUR,
            {
                "hour": now.replace(minute=0, second=0, microsecond=0),
                "method": method,
                "route": route,
                "ms": ms,
                "server_errors": int(status >= SERVER_ERROR),
                "bands": bands_with(ms),
            },
        )
    if ms >= SLOW_MS:
        SlowRequest.objects.using(MONITORING_DB).create(
            occurred_at=now,
            method=method,
            route=route,
            status=status,
            duration_ms=ms,
            request_id=request_id,
            user_id=user_id,
        )
