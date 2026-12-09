from datetime import timedelta

import pytest
from django.urls import reverse
from rest_framework.test import APIClient

from accounts import codes
from accounts.models import SignInCode

PHONE = "+250788123456"
CODE_URL = reverse("auth-code")
SIGN_IN_URL = reverse("auth-sign-in")


def ask_code(identifier=PHONE, ip="10.0.0.1"):
    return APIClient().post(CODE_URL, {"identifier": identifier}, format="json", REMOTE_ADDR=ip)


def age_codes(by):
    """Moves every code `by` into the past, as if time had passed."""
    for code in SignInCode.objects.all():
        SignInCode.objects.filter(pk=code.pk).update(created_at=code.created_at - by)


def try_code(challenge, code):
    return APIClient().post(SIGN_IN_URL, {"challenge": challenge, "code": code}, format="json")


@pytest.mark.django_db
def test_a_new_code_waits_a_minute():
    ask_code()

    response = ask_code()

    assert response.status_code == 429
    assert response.json()["code"] == "too_many_codes"
    assert 0 < int(response.headers["Retry-After"]) <= codes.RESEND_AFTER.total_seconds() + 1


@pytest.mark.django_db
def test_sends_per_phone_are_limited_per_hour():
    for _ in range(codes.SENDS_PER_HOUR):
        assert ask_code().status_code == 202
        age_codes(codes.RESEND_AFTER)

    assert ask_code().status_code == 429
    assert ask_code("+250722654321").status_code == 202


@pytest.mark.django_db
def test_sends_per_network_address_are_limited():
    for number in range(codes.SENDS_PER_IP_PER_HOUR):
        assert ask_code(f"+25078800{number:04d}").status_code == 202

    assert ask_code("+250788999999").status_code == 429
    assert ask_code("+250788999999", ip="10.0.0.2").status_code == 202


@pytest.mark.django_db
def test_the_platform_daily_limit_pauses_all_codes(settings):
    settings.SIGN_IN_CODES_DAILY_LIMIT = 2
    ask_code("+250788000001")
    ask_code("+250788000002")

    assert ask_code("+250788000003").status_code == 429


@pytest.mark.django_db
def test_a_code_stops_working_after_five_wrong_tries(sent_codes):
    challenge = ask_code().json()["challenge"]
    right = sent_codes[0][1]
    wrong = "000000" if right != "000000" else "111111"

    for _ in range(codes.MAX_FAILED_ATTEMPTS):
        assert try_code(challenge, wrong).status_code == 400

    assert try_code(challenge, right).status_code == 400


@pytest.mark.django_db
def test_new_codes_do_not_reset_the_wrong_tries_count(sent_codes):
    failures = 0
    while failures < codes.MAX_FAILED_PER_HOUR:
        age_codes(codes.RESEND_AFTER)
        challenge = ask_code().json()["challenge"]
        wrong = "000000" if sent_codes[-1][1] != "000000" else "111111"
        for _ in range(codes.MAX_FAILED_ATTEMPTS):
            try_code(challenge, wrong)
            failures += 1

    age_codes(codes.RESEND_AFTER)
    challenge = ask_code().json()["challenge"]
    response = try_code(challenge, sent_codes[-1][1])

    assert response.status_code == 429


@pytest.mark.django_db
def test_old_codes_no_longer_count(sent_codes):
    for _ in range(codes.SENDS_PER_HOUR):
        ask_code()
        age_codes(codes.RESEND_AFTER)
    age_codes(timedelta(hours=1))

    assert ask_code().status_code == 202
