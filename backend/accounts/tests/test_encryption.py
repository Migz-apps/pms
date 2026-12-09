import pytest
from cryptography.fernet import Fernet, InvalidToken
from django.core.exceptions import FieldError
from django.db import connection
from django.test import override_settings
from django.urls import reverse

from accounts.encryption import decrypt, encrypt
from accounts.models import User

PHONE = "+250788123456"
EMAIL = "owner@example.com"


def stored_contacts(user):
    with connection.cursor() as cursor:
        cursor.execute("SELECT phone, email FROM accounts_user WHERE id = %s", [user.pk])
        return cursor.fetchone()


@pytest.mark.django_db
def test_phone_and_email_are_stored_encrypted():
    user = User.objects.create_user(phone=PHONE, email=EMAIL)

    phone, email = stored_contacts(user)

    assert PHONE not in phone
    assert EMAIL not in email
    user.refresh_from_db()
    assert (user.phone, user.email) == (PHONE, EMAIL)


def test_the_same_phone_never_encrypts_to_the_same_text():
    assert encrypt(PHONE) != encrypt(PHONE)
    assert decrypt(encrypt(PHONE)) == PHONE


@pytest.mark.django_db
def test_encrypted_fields_cannot_be_searched_directly():
    with pytest.raises(FieldError):
        User.objects.filter(phone=PHONE).exists()


@pytest.mark.django_db
def test_finding_an_account_is_one_indexed_lookup(django_assert_num_queries):
    User.objects.create_user(phone=PHONE, email=EMAIL)

    with django_assert_num_queries(1):
        assert User.objects.get_by_phone_or_email(PHONE).email == EMAIL
    with django_assert_num_queries(1):
        assert User.objects.get_by_phone_or_email("OWNER@example.COM").phone == PHONE


@pytest.mark.django_db
def test_old_keys_still_decrypt_after_rotation(settings):
    user = User.objects.create_user(phone=PHONE)
    old_keys = settings.FIELD_ENCRYPTION_KEYS
    stored_before = stored_contacts(user)[0]

    with override_settings(FIELD_ENCRYPTION_KEYS=[Fernet.generate_key().decode(), *old_keys]):
        user.refresh_from_db()
        assert user.phone == PHONE
        user.save()
        rotated = stored_contacts(user)[0]
        user.refresh_from_db()
        assert user.phone == PHONE

    # Re-saved with the new key: the old keys alone can no longer read it.
    assert rotated != stored_before
    with pytest.raises(InvalidToken):
        User.objects.get(pk=user.pk)


@pytest.mark.django_db
def test_admin_finds_accounts_by_their_full_phone_or_email(client):
    admin = User.objects.create_superuser(phone="+250722000000", password="a-long-test-password")
    client.force_login(admin)
    User.objects.create_user(phone=PHONE, full_name="Aline")
    User.objects.create_user(email=EMAIL, full_name="Jean")
    url = reverse("admin:accounts_user_changelist")

    by_national_number = client.get(url, {"q": "0788 123 456"})
    by_email = client.get(url, {"q": EMAIL.upper()})
    by_partial_phone = client.get(url, {"q": "0788"})

    assert [u.full_name for u in by_national_number.context["cl"].result_list] == ["Aline"]
    assert [u.full_name for u in by_email.context["cl"].result_list] == ["Jean"]
    assert list(by_partial_phone.context["cl"].result_list) == []
