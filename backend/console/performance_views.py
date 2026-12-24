"""Performance: how each API endpoint answered over the last day or week (from the hourly
totals), the slow requests one by one, and the database's size."""

from datetime import timedelta

from django.db import connection
from django.utils import timezone
from rest_framework import serializers
from rest_framework.response import Response

from console.permissions import ConsoleListView, ConsoleView
from monitoring import health
from monitoring.models import SlowRequest
from monitoring.timings import TIME_BANDS_MS, percentile

TOP_ENDPOINTS = 50
PERIOD_HOURS = (24, 168)

ENDPOINT_TOTALS = """
SELECT method, route, sum(requests), sum(total_ms), max(max_ms), sum(server_errors)
FROM monitoring_endpointhour
WHERE hour >= %s
GROUP BY method, route
"""
ENDPOINT_BANDS = """
SELECT h.method, h.route, band.position, sum(band.count)
FROM monitoring_endpointhour AS h,
     unnest(h.bands) WITH ORDINALITY AS band(count, position)
WHERE h.hour >= %s
GROUP BY h.method, h.route, band.position
"""


class PeriodSerializer(serializers.Serializer):
    hours = serializers.ChoiceField(choices=PERIOD_HOURS, default=PERIOD_HOURS[0])


def endpoints(since):
    """Each endpoint's figures since `since`, where the most time went first."""
    with connection.cursor() as cursor:
        cursor.execute(ENDPOINT_TOTALS, [since])
        totals = cursor.fetchall()
        cursor.execute(ENDPOINT_BANDS, [since])
        bands = {}
        for method, route, position, count in cursor.fetchall():
            bands.setdefault((method, route), [0] * (len(TIME_BANDS_MS) + 1))[position - 1] = count
    rows = [
        {
            "method": method,
            "route": route,
            "requests": requests,
            "average_ms": round(total_ms / requests) if requests else None,
            "p50_ms": percentile(bands.get((method, route), []), 0.5),
            "p95_ms": percentile(bands.get((method, route), []), 0.95),
            "max_ms": max_ms,
            "server_errors": server_errors,
            "total_ms": total_ms,
        }
        for method, route, requests, total_ms, max_ms, server_errors in totals
    ]
    rows.sort(key=lambda row: row["total_ms"], reverse=True)
    return rows[:TOP_ENDPOINTS]


class PerformanceView(ConsoleView):
    """GET ?hours=24|168: endpoints and the database. A percentile is null when it is slower
    than the last time band (over 5 seconds)."""

    def get(self, request):
        period = PeriodSerializer(data=request.query_params)
        period.is_valid(raise_exception=True)
        since = timezone.now() - timedelta(hours=period.validated_data["hours"])
        rows = endpoints(since)
        return Response(
            {
                "hours": period.validated_data["hours"],
                "time_bands_ms": TIME_BANDS_MS,
                "requests": sum(row["requests"] for row in rows),
                "server_errors": sum(row["server_errors"] for row in rows),
                "endpoints": rows,
                "database": health.database(),
            }
        )


class SlowRequestsView(ConsoleListView):
    """GET: requests that took a second or more, newest first, with their request ID."""

    def get(self, request):
        return self.page_of(
            SlowRequest.objects.all(),
            lambda slow: {
                "occurred_at": slow.occurred_at,
                "method": slow.method,
                "route": slow.route,
                "status": slow.status,
                "duration_ms": slow.duration_ms,
                "request_id": slow.request_id,
            },
        )
