import pytest
from django.urls import reverse

from accounts.models import User
from audit.models import AuditEvent

PASSWORD = "a-long-test-password"


@pytest.fixture
def admin_user():
    return User.objects.create_superuser(phone="+250722000000", password=PASSWORD)


@pytest.fixture
def signed_in(client, admin_user):
    client.force_login(admin_user)
    return client


def change_form(user, **changes):
    data = {
        "phone": user.phone or "",
        "email": user.email or "",
        "full_name": user.full_name,
        "preferred_language": user.preferred_language,
        "is_active": "on" if user.is_active else "",
    }
    data.update(changes)
    return {key: value for key, value in data.items() if value != ""}


@pytest.mark.django_db
def test_suspending_an_account_is_audited(signed_in, admin_user):
    user = User.objects.create_user(phone="+250788123456", full_name="Aline")

    response = signed_in.post(
        reverse("admin:accounts_user_change", args=[user.pk]),
        change_form(user, is_active="", full_name="Aline U."),
    )

    assert response.status_code == 302
    event = AuditEvent.objects.get(action="account.changed_in_admin")
    assert event.actor_id == admin_user.pk
    assert event.changes == {"is_active": [True, False], "full_name": ["hidden", "hidden"]}


@pytest.mark.django_db
def test_setting_a_password_in_the_admin_is_audited(signed_in):
    user = User.objects.create_user(phone="+250788123456")

    response = signed_in.post(
        reverse("admin:auth_user_password_change", args=[user.pk]),
        {"password1": "Another-long-pass-42", "password2": "Another-long-pass-42"},
    )

    assert response.status_code == 302
    assert AuditEvent.objects.filter(
        action="account.password_set_in_admin", target_id=str(user.pk)
    ).exists()


@pytest.mark.django_db
def test_accounts_created_in_the_admin_are_audited(signed_in):
    signed_in.post(
        reverse("admin:accounts_user_add"),
        {"phone": "0788 123 456", "email": "", "full_name": "", "usable_password": "false"},
    )

    assert AuditEvent.objects.filter(action="account.created").exists()
