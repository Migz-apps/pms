"""The platform team: every member sees it, only the founding owner changes it."""

import pytest
from django.urls import reverse

from accounts.models import User
from audit import actions
from audit.models import AuditEvent
from console.models import PlatformMember, PlatformRole
from console.tests.conftest import console_client, new_phone
from countries.models import Country
from organisations.models import Membership, Organisation, Role

pytestmark = pytest.mark.django_db

TEAM = reverse("console-team")


def member_url(user, name="console-member"):
    return reverse(name, args=[user.platform_member.pk])


def test_the_founding_owner_adds_a_support_member_with_a_new_account(founding_owner):
    body = {"full_name": "Aline Support", "identifier": "0788 320 001", "role": "support"}

    response = console_client(founding_owner).post(TEAM, body)

    assert response.status_code == 201
    assert response.json()["has_password"] is False
    member = PlatformMember.objects.select_related("user").get(user__full_name="Aline Support")
    assert member.role == PlatformRole.SUPPORT
    assert member.added_by == founding_owner
    assert not member.user.has_usable_password()
    assert AuditEvent.objects.filter(action=actions.PLATFORM_MEMBER_ADDED).count() == 1


def test_a_member_can_be_added_by_email(founding_owner):
    body = {"full_name": "Owner Two", "identifier": "owner.two@example.com", "role": "owner"}

    response = console_client(founding_owner).post(TEAM, body)

    assert response.status_code == 201
    assert response.json()["contact"] == "o***@example.com"


@pytest.mark.parametrize("role", [PlatformRole.OWNER, PlatformRole.SUPPORT])
def test_other_members_see_the_team_but_cannot_change_it(make_member, founding_owner, role):
    client = console_client(make_member(role=role))
    body = {"full_name": "Someone", "identifier": new_phone(), "role": "support"}

    assert client.get(TEAM).status_code == 200
    assert client.post(TEAM, body).status_code == 403
    assert client.delete(member_url(founding_owner)).status_code == 403


def test_an_account_working_in_an_organisation_cannot_join(founding_owner):
    user = User.objects.create_user(phone="+250788320002")
    organisation = Organisation.objects.create(name="Homes", country=Country.objects.get(pk="RW"))
    Membership.objects.create(organisation=organisation, user=user, role=Role.OWNER)
    body = {"full_name": "Landlord", "identifier": "+250788320002", "role": "support"}

    response = console_client(founding_owner).post(TEAM, body)

    assert response.status_code == 400
    assert response.json()["errors"][0]["code"] == "has_other_roles"


def test_an_existing_app_account_without_roles_can_join(founding_owner):
    user = User.objects.create_user(phone="+250788320003", full_name="Kept Name")
    body = {"full_name": "Typed Name", "identifier": "+250788320003", "role": "support"}

    response = console_client(founding_owner).post(TEAM, body)

    assert response.status_code == 201
    user.refresh_from_db()
    assert (user.full_name, user.platform_member.role) == ("Kept Name", "support")


def test_the_founding_owner_changes_roles_but_not_their_own(founding_owner, make_member):
    support = make_member()
    client = console_client(founding_owner)

    changed = client.patch(member_url(support), {"role": "owner"})
    own = client.patch(member_url(founding_owner), {"role": "support"})

    assert changed.status_code == 200
    assert changed.json()["role"] == "owner"
    assert own.status_code == 400


def test_removing_a_member_ends_their_sessions(founding_owner, make_member):
    support = make_member()
    their_session = console_client(support)

    response = console_client(founding_owner).delete(member_url(support))

    assert response.status_code == 204
    assert not PlatformMember.objects.filter(user=support).exists()
    support.refresh_from_db()
    assert not support.has_usable_password()
    assert their_session.get(reverse("console-me")).status_code == 401


def test_resetting_a_sign_in_ends_sessions_and_asks_for_a_new_password(founding_owner, make_member):
    support = make_member()
    their_session = console_client(support)

    response = console_client(founding_owner).post(member_url(support, "console-reset-sign-in"))

    assert response.status_code == 204
    support.refresh_from_db()
    assert not support.has_usable_password()
    assert their_session.get(reverse("console-me")).status_code == 401
    assert AuditEvent.objects.filter(action=actions.PLATFORM_SIGN_IN_RESET).count() == 1


def test_query_count_of_the_team(founding_owner, make_member, django_assert_num_queries):
    for _ in range(3):
        make_member()
    client = console_client(founding_owner)

    # Session, account, member, the team, then three to renew the session's 30 minutes.
    with django_assert_num_queries(7):
        response = client.get(TEAM)

    assert len(response.json()) == 4
