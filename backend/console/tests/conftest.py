import itertools

import pytest
from django.utils import timezone
from rest_framework.test import APIClient

from accounts.models import User
from console.models import PlatformMember, PlatformRole
from console.permissions import SIGNED_IN_AT

PASSWORD = "a-long-console-password"
_numbers = itertools.count(300_000)


@pytest.fixture(autouse=True)
def _fast_password_hashing(settings):
    """The real hasher takes about a second a password; tests only need the same rules."""
    settings.PASSWORD_HASHERS = ["django.contrib.auth.hashers.MD5PasswordHasher"]


def new_phone():
    return f"+250788{next(_numbers):06d}"


@pytest.fixture
def make_member(db):
    def make(role=PlatformRole.SUPPORT, founding=False, password=PASSWORD, **contact):
        """A platform team account; the founding owner when `founding`."""
        user = User.objects.create_user(
            **(contact or {"phone": new_phone()}),
            password=password,
            full_name="Team Member",
            is_staff=founding,
            is_superuser=founding,
        )
        PlatformMember.objects.create(user=user, role=PlatformRole.OWNER if founding else role)
        return user

    return make


@pytest.fixture
def founding_owner(make_member):
    return make_member(founding=True)


def console_client(user, signed_in_at=None):
    """A browser signed in to the console as `user`, as the two sign-in steps leave it."""
    client = APIClient()
    client.force_login(user)
    session = client.session
    session[SIGNED_IN_AT] = (signed_in_at or timezone.now()).timestamp()
    session.save()
    return client
