import pytest
from django.urls import reverse

from accounts.models import User

PASSWORD = "a-long-test-password"


@pytest.fixture
def superuser_client(client):
    superuser = User.objects.create_superuser(phone="+250788123456", password=PASSWORD)
    client.force_login(superuser)
    return client


@pytest.mark.django_db
def test_admin_lists_users(superuser_client):
    response = superuser_client.get(reverse("admin:accounts_user_changelist"))

    assert response.status_code == 200


@pytest.mark.django_db
def test_admin_creates_an_email_only_user_without_password(superuser_client):
    response = superuser_client.post(
        reverse("admin:accounts_user_add"),
        {"phone": "", "email": "tenant@example.com", "full_name": "", "usable_password": "false"},
    )

    assert response.status_code == 302
    user = User.objects.get_by_phone_or_email("tenant@example.com")
    assert user.phone is None
    assert not user.has_usable_password()


@pytest.mark.django_db
def test_admin_refuses_a_user_without_phone_and_email(superuser_client):
    response = superuser_client.post(
        reverse("admin:accounts_user_add"),
        {"phone": "", "email": "", "full_name": "", "usable_password": "false"},
    )

    assert response.status_code == 200
    assert not User.objects.filter(is_superuser=False).exists()
