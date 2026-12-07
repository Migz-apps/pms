import pytest
from django.contrib.auth import authenticate
from django.urls import reverse

from accounts.models import User

PHONE = "+250788123456"
PASSWORD = "a-long-test-password"


@pytest.mark.django_db
def test_sign_in_accepts_the_number_as_people_type_it():
    user = User.objects.create_user(phone=PHONE, password=PASSWORD)

    assert authenticate(username="0788 123 456", password=PASSWORD) == user
    assert authenticate(username="00250-788-123-456", password=PASSWORD) == user


@pytest.mark.django_db
def test_sign_in_with_an_invalid_number_is_refused():
    User.objects.create_user(phone=PHONE, password=PASSWORD)

    assert authenticate(username="0758 123 456", password=PASSWORD) is None


@pytest.fixture
def superuser_client(client):
    superuser = User.objects.create_superuser(phone="+250722000000", password=PASSWORD)
    client.force_login(superuser)
    return client


@pytest.mark.django_db
def test_admin_stores_a_national_number_in_international_format(superuser_client):
    response = superuser_client.post(
        reverse("admin:accounts_user_add"),
        {"phone": "00250 788 123 456", "email": "", "full_name": "", "usable_password": "false"},
    )

    assert response.status_code == 302
    assert User.objects.filter(phone=PHONE).exists()


@pytest.mark.django_db
def test_admin_refuses_an_invalid_number(superuser_client):
    response = superuser_client.post(
        reverse("admin:accounts_user_add"),
        {"phone": "0758 123 456", "email": "", "full_name": "", "usable_password": "false"},
    )

    assert response.status_code == 200
    assert not User.objects.filter(is_superuser=False).exists()
