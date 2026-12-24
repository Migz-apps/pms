import io

import pytest
from django.core.management import CommandError, call_command

from accounts.models import User
from audit import actions
from audit.models import AuditEvent
from console.models import PlatformMember, PlatformRole
from countries.models import Country
from organisations.models import Membership, Organisation, Role

pytestmark = pytest.mark.django_db


def make_owner(*args):
    call_command("create_platform_owner", *args, stdout=io.StringIO())


def test_the_founding_owner_is_made_without_a_password():
    make_owner("--phone", "0788 330 001", "--name", "Platform Owner")

    member = PlatformMember.objects.select_related("user").get()
    user = member.user
    assert (member.role, member.is_founding_owner) == (PlatformRole.OWNER, True)
    assert (user.is_staff, user.full_name) == (True, "Platform Owner")
    assert not user.has_usable_password()
    assert AuditEvent.objects.filter(action=actions.PLATFORM_OWNER_SET).count() == 1


def test_a_new_account_needs_a_name():
    with pytest.raises(CommandError, match="--name"):
        make_owner("--email", "owner@example.com")


def test_there_is_only_one_founding_owner(founding_owner):
    with pytest.raises(CommandError, match="already a founding owner"):
        make_owner("--email", "second@example.com", "--name", "Second")


def test_an_account_in_an_organisation_cannot_be_it():
    user = User.objects.create_user(phone="+250788330002")
    organisation = Organisation.objects.create(name="Homes", country=Country.objects.get(pk="RW"))
    Membership.objects.create(organisation=organisation, user=user, role=Role.OWNER)

    with pytest.raises(CommandError, match="landlord, tenant or staff"):
        make_owner("--phone", "+250788330002")


def test_running_it_again_resets_the_founding_owners_sign_in(founding_owner):
    founding_owner.refresh_from_db()
    assert founding_owner.has_usable_password()

    make_owner("--phone", founding_owner.phone)

    founding_owner.refresh_from_db()
    assert not founding_owner.has_usable_password()
    assert PlatformMember.objects.count() == 1
