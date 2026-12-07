import pytest
from django.urls import reverse
from rest_framework.exceptions import ErrorDetail
from rest_framework.permissions import AllowAny
from rest_framework.test import APIClient, APIRequestFactory
from rest_framework.views import APIView

from core.api.errors import PROBLEM_CONTENT_TYPE, flatten_errors


class BrokenView(APIView):
    authentication_classes = ()
    permission_classes = (AllowAny,)

    def get(self, request):
        raise RuntimeError("database password is hunter2")


@pytest.mark.django_db
def test_not_found_is_a_problem_document():
    response = APIClient().get(reverse("country-detail", args=["ZZ"]))

    assert response.status_code == 404
    assert response["Content-Type"] == PROBLEM_CONTENT_TYPE
    body = response.json()
    assert body["type"] == "about:blank"
    assert body["title"] == "Not Found"
    assert body["status"] == 404
    assert body["code"] == "not_found"
    assert body["errors"] == []
    assert body["request_id"] == response["X-Request-ID"]


def test_method_not_allowed_has_its_code():
    response = APIClient().post(reverse("health"))

    assert response.status_code == 405
    assert response.json()["code"] == "method_not_allowed"


@pytest.mark.django_db
def test_signed_out_caller_gets_not_authenticated():
    response = APIClient().get(reverse("organisation-list"))

    assert response.json()["code"] == "not_authenticated"


def test_unexpected_errors_reveal_nothing(caplog):
    request = APIRequestFactory().get("/broken")

    response = BrokenView.as_view()(request)

    assert response.status_code == 500
    assert response.data["code"] == "internal_error"
    assert "hunter2" not in str(response.data)
    assert "RuntimeError" in caplog.text


def test_field_errors_are_flattened_with_dotted_paths():
    detail = {
        "phone": [ErrorDetail("Enter a valid mobile number.", code="invalid_phone")],
        "items": [{}, {"amount": [ErrorDetail("Too many decimals.", code="invalid_amount")]}],
        "non_field_errors": [ErrorDetail("Dates overlap.", code="overlap")],
    }

    assert flatten_errors(detail) == [
        {"field": "phone", "code": "invalid_phone", "message": "Enter a valid mobile number."},
        {"field": "items.1.amount", "code": "invalid_amount", "message": "Too many decimals."},
        {"field": None, "code": "overlap", "message": "Dates overlap."},
    ]


def test_errors_without_a_field_have_field_null():
    assert flatten_errors([ErrorDetail("Not allowed.", code="nope")]) == [
        {"field": None, "code": "nope", "message": "Not allowed."}
    ]
