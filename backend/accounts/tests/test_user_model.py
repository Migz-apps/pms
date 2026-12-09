import uuid

import pytest
from django.core.exceptions import ValidationError
from django.db import IntegrityError, transaction

from accounts.models import User

PHONE = "+250788123456"
OTHER_PHONE = "+250722654321"
UUID_V7 = 7
# Bits after the 48-bit millisecond timestamp; IDs from the same millisecond are unordered.
UUID_RANDOM_BITS = 80


@pytest.mark.django_db
def test_database_assigns_a_time_ordered_id():
    first = User.objects.create_user(phone=PHONE)
    second = User.objects.create_user(phone=OTHER_PHONE)

    assert isinstance(first.id, uuid.UUID)
    assert first.id.version == UUID_V7
    assert first.id.int >> UUID_RANDOM_BITS <= second.id.int >> UUID_RANDOM_BITS


@pytest.mark.django_db
def test_user_can_have_only_a_phone():
    user = User.objects.create_user(phone=PHONE)

    assert user.email is None
    assert str(user) == PHONE


@pytest.mark.django_db
def test_user_can_have_only_an_email():
    user = User.objects.create_user(email="owner@Example.com")

    assert user.phone is None
    assert user.email == "owner@example.com"
    assert str(user) == "owner@example.com"


@pytest.mark.django_db
def test_user_needs_a_phone_or_an_email():
    with pytest.raises(ValueError, match="phone number or an email"):
        User.objects.create_user(phone="", email="")


@pytest.mark.django_db
def test_database_refuses_a_user_without_phone_and_email():
    with pytest.raises(IntegrityError), transaction.atomic():
        User.objects.bulk_create([User(phone=None, email=None)])


@pytest.mark.django_db
def test_phone_must_be_in_international_format():
    with pytest.raises(ValidationError) as error:
        User.objects.create_user(phone="0788123456")

    assert "phone" in error.value.message_dict


@pytest.mark.django_db
def test_phone_is_unique():
    User.objects.create_user(phone=PHONE)

    with pytest.raises(ValidationError) as error:
        User.objects.create_user(phone=PHONE)

    assert "phone" in error.value.message_dict


@pytest.mark.django_db
def test_email_is_unique_ignoring_case():
    User.objects.create_user(email="owner@example.com")

    with pytest.raises(ValidationError):
        User.objects.create_user(email="OWNER@example.com")
    # bulk_create skips save(), so the fingerprint is set by hand as save() would.
    duplicate = User(email="Owner@Example.com")
    duplicate.set_fingerprints()
    with pytest.raises(IntegrityError), transaction.atomic():
        User.objects.bulk_create([duplicate])


@pytest.mark.django_db
def test_many_users_may_have_no_email_or_no_phone():
    User.objects.create_user(phone=PHONE)
    User.objects.create_user(phone=OTHER_PHONE)
    User.objects.create_user(email="a@example.com")
    User.objects.create_user(email="b@example.com")

    assert User.objects.count() == 4


@pytest.mark.django_db
def test_user_without_password_cannot_use_password_sign_in():
    user = User.objects.create_user(phone=PHONE)

    assert not user.has_usable_password()


@pytest.mark.django_db
def test_create_superuser_sets_admin_flags():
    admin = User.objects.create_superuser(phone=PHONE, password="a-long-test-password")

    assert admin.is_staff
    assert admin.is_superuser
    assert admin.check_password("a-long-test-password")


@pytest.mark.django_db
def test_superuser_needs_a_password():
    with pytest.raises(ValueError, match="password"):
        User.objects.create_superuser(phone=PHONE)


@pytest.mark.django_db
def test_new_users_default_to_english():
    user = User.objects.create_user(phone=PHONE)

    assert user.preferred_language == "en"
