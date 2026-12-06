import logging

from django.http import HttpResponse
from django.test import RequestFactory
from django.urls import reverse
from rest_framework.test import APIClient

from core.request_id import NO_REQUEST, RequestIdLogFilter, RequestIdMiddleware


def test_every_response_has_a_request_id():
    response = APIClient().post(reverse("health"))

    assert len(response["X-Request-ID"]) == 32


def test_a_plain_request_id_from_the_caller_is_kept():
    response = APIClient().post(reverse("health"), HTTP_X_REQUEST_ID="app-retry_42.1")

    assert response["X-Request-ID"] == "app-retry_42.1"


def test_an_unsafe_request_id_is_replaced():
    response = APIClient().post(reverse("health"), HTTP_X_REQUEST_ID="bad id\nwith newline")

    assert response["X-Request-ID"] != "bad id\nwith newline"
    assert len(response["X-Request-ID"]) == 32


def test_log_lines_carry_the_request_id():
    seen = {}

    def view(request):
        record = logging.LogRecord("test", logging.INFO, __file__, 1, "msg", None, None)
        RequestIdLogFilter().filter(record)
        seen["log"] = record.request_id
        seen["request"] = request.request_id
        return HttpResponse()

    RequestIdMiddleware(view)(RequestFactory().get("/"))

    assert seen["log"] == seen["request"]


def test_log_lines_outside_a_request_have_a_placeholder():
    record = logging.LogRecord("test", logging.INFO, __file__, 1, "msg", None, None)

    RequestIdLogFilter().filter(record)

    assert record.request_id == NO_REQUEST
