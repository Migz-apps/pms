import pytest
from django.db import OperationalError, connection
from django.urls import reverse
from rest_framework.test import APIClient


@pytest.mark.django_db
def test_health_reports_database_and_postgis():
    response = APIClient().get(reverse("health"))

    assert response.status_code == 200
    assert response.json() == {"status": "ok", "database": "ok", "postgis": True}


def test_health_returns_503_when_database_is_unavailable(monkeypatch):
    def unavailable_cursor(*args, **kwargs):
        raise OperationalError("connection refused")

    monkeypatch.setattr(connection, "cursor", unavailable_cursor)

    response = APIClient().get(reverse("health"))

    assert response.status_code == 503
    assert response.json() == {"status": "error", "database": "unavailable", "postgis": False}


def test_health_is_public_and_read_only():
    response = APIClient().post(reverse("health"))

    assert response.status_code == 405
