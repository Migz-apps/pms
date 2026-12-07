import pytest
from django.urls import reverse
from django.utils.translation import get_language_info
from rest_framework.test import APIClient

from accounts.models import User


@pytest.fixture
def client(db):
    client = APIClient()
    client.force_authenticate(User.objects.create_user(phone="+250788123456"))
    return client


def bad_pull(client, language):
    response = client.get(reverse("sync-pull"), {"cursor": "abc"}, HTTP_ACCEPT_LANGUAGE=language)
    assert response.status_code == 400
    return response


@pytest.mark.parametrize(
    ("language", "detail", "field_message"),
    [
        ("en", "Some fields are not valid.", "Use the cursor from the previous pull."),
        (
            "fr",
            "Certains champs ne sont pas valides.",
            "Utilisez le curseur de la synchronisation précédente.",
        ),
        ("rw", "Hari ibyo wujuje bitari byo.", "Koresha cursor yo mu guhuza amakuru guheruka."),
    ],
)
def test_messages_follow_the_language_the_app_asks_for(client, language, detail, field_message):
    response = bad_pull(client, language)

    body = response.json()
    assert body["detail"] == detail
    assert body["errors"][0]["message"] == field_message
    assert response["Content-Language"] == language


def test_codes_never_change_with_the_language(client):
    codes = {
        bad_pull(client, language).json()["errors"][0]["code"] for language in ["en", "fr", "rw"]
    }

    assert codes == {"invalid_cursor"}


def test_unsupported_languages_get_english(client):
    response = bad_pull(client, "de")

    assert response.json()["detail"] == "Some fields are not valid."
    assert response["Content-Language"] == "en"


def test_regional_variants_use_the_language(client):
    response = bad_pull(client, "fr-RW")

    assert response.json()["detail"] == "Certains champs ne sont pas valides."


def test_kinyarwanda_is_registered_with_django():
    assert get_language_info("rw")["name_local"] == "Ikinyarwanda"
