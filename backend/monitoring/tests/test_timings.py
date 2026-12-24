"""How long API requests take: hourly totals per endpoint, and slow requests on their own."""

import pytest
from rest_framework.test import APIClient

from accounts.models import User
from monitoring import timings
from monitoring.models import EndpointHour, SlowRequest
from monitoring.tests.conftest import recorded, uses_recording
from monitoring.timings import TIME_BANDS_MS, percentile, readable_route


@pytest.mark.parametrize(
    ("route", "readable"),
    [
        ("api/v1/me", "/api/v1/me"),
        ("api/v1/^buildings/(?P<pk>[^/.]+)$", "/api/v1/buildings/<pk>"),
        ("api/v1/my-receipts/<uuid:pk>/pdf", "/api/v1/my-receipts/<pk>/pdf"),
    ],
)
def test_routes_are_shown_without_regex_syntax(route, readable):
    assert readable_route(route) == readable


def test_percentiles_come_from_the_time_bands():
    bands = [0] * (len(TIME_BANDS_MS) + 1)
    bands[0] = 90  # up to 50 ms
    bands[4] = 10  # up to 1,000 ms

    assert percentile(bands, 0.5) == 50
    assert percentile(bands, 0.95) == 1000
    assert percentile([0] * len(bands), 0.5) is None
    assert percentile([0] * (len(bands) - 1) + [3], 0.5) is None


@uses_recording
def test_api_requests_add_to_their_endpoints_hour(recording):
    user = User.objects.create_user(phone="+250788555004")
    client = APIClient()
    client.force_authenticate(user)

    client.get("/api/v1/me")
    client.get("/api/v1/me")
    APIClient().get("/api/v1/health")

    hours = {row.route: row for row in recorded(EndpointHour)}
    me = hours["/api/v1/me"]
    assert (me.method, me.requests, me.server_errors) == ("GET", 2, 0)
    assert sum(me.bands) == 2
    assert me.max_ms * 2 >= me.total_ms
    assert hours["/api/v1/health"].requests == 1


@uses_recording
def test_pages_outside_the_api_are_not_timed(recording):
    APIClient().get("/admin/login/")

    assert not recorded(EndpointHour).exists()


@uses_recording
def test_server_errors_are_counted(recording):
    timings.record("POST", "/api/v1/sync/push", 500, 30)

    assert recorded(EndpointHour).get().server_errors == 1


@uses_recording
def test_only_slow_requests_are_kept_one_by_one(recording):
    timings.record("GET", "/api/v1/balances", 200, 999, request_id="fast")
    timings.record("GET", "/api/v1/balances", 200, 1500, request_id="slow")

    slow = recorded(SlowRequest).get()
    assert (slow.request_id, slow.duration_ms, slow.route) == ("slow", 1500, "/api/v1/balances")
    assert recorded(EndpointHour).get().requests == 2
