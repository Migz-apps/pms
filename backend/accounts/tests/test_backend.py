import pytest
from django.contrib.auth import authenticate

from accounts.models import User

PHONE = "+250788123456"
EMAIL = "owner@example.com"
PASSWORD = "a-long-test-password"


@pytest.fixture
def user():
    return User.objects.create_user(phone=PHONE, email=EMAIL, password=PASSWORD)


@pytest.mark.django_db
def test_signs_in_with_phone(user):
    assert authenticate(username=PHONE, password=PASSWORD) == user


@pytest.mark.django_db
def test_signs_in_with_email_in_any_case(user):
    assert authenticate(username="Owner@Example.COM", password=PASSWORD) == user


@pytest.mark.django_db
def test_wrong_password_is_refused(user):
    assert authenticate(username=PHONE, password="wrong-password") is None


@pytest.mark.django_db
def test_unknown_account_is_refused():
    assert authenticate(username="+250799000000", password=PASSWORD) is None


@pytest.mark.django_db
def test_inactive_user_is_refused(user):
    user.is_active = False
    user.save()

    assert authenticate(username=PHONE, password=PASSWORD) is None


@pytest.mark.django_db
def test_missing_credentials_are_refused(user):
    assert authenticate(username=PHONE, password=None) is None
    assert authenticate(username="", password=PASSWORD) is None
