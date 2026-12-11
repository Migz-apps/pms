from django.core.files.uploadedfile import SimpleUploadedFile
from rest_framework.parsers import JSONParser, MultiPartParser
from rest_framework.request import Request
from rest_framework.test import APIRequestFactory

from core.api.idempotency import request_fingerprint


def upload_request(content, name="photo.jpg", **fields):
    upload = SimpleUploadedFile(name, content, content_type="image/jpeg")
    django_request = APIRequestFactory().post(
        "/api/v1/uploads", {"photo": upload, **fields}, format="multipart"
    )
    return Request(django_request, parsers=[MultiPartParser()])


def test_a_retried_upload_has_the_same_fingerprint():
    first = request_fingerprint(upload_request(b"same bytes", unit="u1"))
    again = request_fingerprint(upload_request(b"same bytes", unit="u1"))

    assert first == again


def test_a_different_file_or_field_changes_the_fingerprint():
    original = request_fingerprint(upload_request(b"photo one", unit="u1"))

    assert request_fingerprint(upload_request(b"photo two", unit="u1")) != original
    assert request_fingerprint(upload_request(b"photo one", unit="u2")) != original


def test_the_file_can_still_be_read_after_fingerprinting():
    request = upload_request(b"photo bytes")

    request_fingerprint(request)

    assert request.data["photo"].read() == b"photo bytes"


def test_json_bodies_are_fingerprinted_as_before():
    django_request = APIRequestFactory().post("/api/v1/things", {"name": "A"}, format="json")
    request = Request(django_request, parsers=[JSONParser()])

    assert request_fingerprint(request) == request_fingerprint(
        Request(
            APIRequestFactory().post("/api/v1/things", {"name": "A"}, format="json"),
            parsers=[JSONParser()],
        )
    )
