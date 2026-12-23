import pytest
from django.urls import reverse

from audit.models import AuditEvent
from notifications.kinds import Kind
from notifications.models import Notification
from organisations import invitations
from organisations.models import MemberInvitation, Role
from properties.models import Building

INVITATIONS = reverse("member-invitation-list")


def invite(client, contact, role=Role.STAFF, **fields):
    return client.post(INVITATIONS, {"contact": contact, "role": role, **fields}, format="json")


@pytest.fixture
def team(make_organisation, add_member, client_for):
    """An organisation with its owner's and a manager's clients."""
    organisation, owner = make_organisation()
    manager = add_member(organisation, Role.MANAGER)
    return (
        organisation,
        client_for(owner, organisation),
        client_for(manager.user, organisation),
    )


@pytest.mark.django_db
def test_a_manager_invites_by_phone_as_typed(team, make_user):
    _, _, manager = team
    invited = make_user(landlord=False, phone="+250788999111")

    response = invite(manager, "0788 999 111", job_title="caretaker")

    assert response.status_code == 201, response.json()
    body = response.json()
    assert (body["contact"], body["status"], body["job_title"]) == (
        "+250788999111",
        "pending",
        "caretaker",
    )
    notice = Notification.objects.get(recipient=invited)
    assert (notice.kind, notice.values["role"]) == (Kind.MEMBER_INVITED, "staff")


@pytest.mark.django_db
def test_emails_are_invited_in_lower_case(team):
    _, owner, _ = team

    response = invite(owner, " Caretaker@Example.COM ")

    assert response.json()["contact"] == "caretaker@example.com"


@pytest.mark.django_db
def test_inviting_never_says_whether_an_account_exists(team):
    _, owner, _ = team

    response = invite(owner, "nobody@example.com")

    assert response.status_code == 201
    assert not Notification.objects.exists()


@pytest.mark.django_db
def test_members_are_not_invited_again(team, add_member):
    organisation, owner, _ = team
    staff = add_member(organisation, Role.STAFF)

    response = invite(owner, staff.user.phone)

    assert response.status_code == 400
    assert response.json()["errors"][0]["code"] == "already_member"


@pytest.mark.django_db
def test_only_owners_invite_owners(team, add_member, client_for):
    organisation, owner, manager = team
    staff = add_member(organisation, Role.STAFF)

    assert invite(manager, "new@example.com", Role.OWNER).status_code == 403
    assert invite(client_for(staff.user, organisation), "x@example.com").status_code == 403
    assert client_for(staff.user, organisation).get(INVITATIONS).status_code == 403
    assert invite(owner, "new@example.com", Role.OWNER).status_code == 201


@pytest.mark.django_db
def test_buildings_are_for_staff_of_the_organisation(team, make_organisation):
    organisation, owner, _ = team
    mine = Building.objects.create(organisation=organisation, name="Mine", address="KG 1")
    other, _ = make_organisation(name="Other")
    theirs = Building.objects.create(organisation=other, name="Theirs", address="KG 2")

    for_manager = invite(owner, "a@example.com", Role.MANAGER, buildings=[str(mine.pk)])
    foreign = invite(owner, "b@example.com", buildings=[str(theirs.pk)])
    staff = invite(owner, "c@example.com", buildings=[str(mine.pk)])

    assert for_manager.json()["errors"][0]["code"] == "not_staff"
    assert foreign.status_code == 400
    assert staff.json()["buildings"] == [str(mine.pk)]


@pytest.mark.django_db
def test_a_new_invitation_replaces_the_open_one(team):
    _, owner, _ = team
    first = invite(owner, "a@example.com").json()

    invite(owner, "A@example.com", Role.MANAGER)

    listed = owner.get(INVITATIONS).json()["results"]
    assert [row["role"] for row in listed] == ["manager"]
    assert MemberInvitation.objects.get(pk=first["id"]).cancelled_at is not None


@pytest.mark.django_db
def test_invitations_per_day_are_limited(team, monkeypatch):
    _, owner, _ = team
    monkeypatch.setattr(invitations, "PER_DAY", 1)
    invite(owner, "a@example.com")

    response = invite(owner, "b@example.com")

    assert response.status_code == 429
    assert response.json()["code"] == "too_many_invitations"


@pytest.mark.django_db
def test_cancelling_closes_the_invitation(team):
    _, owner, manager = team
    created = invite(owner, "a@example.com").json()
    url = reverse("member-invitation-detail", args=[created["id"]])

    assert manager.delete(url).status_code == 204
    assert owner.get(INVITATIONS).json()["results"] == []
    assert manager.delete(url).status_code == 404


@pytest.mark.django_db
def test_the_audit_log_never_keeps_the_contact(team):
    _, owner, _ = team

    invite(owner, "secret@example.com", job_title="security")

    (event,) = AuditEvent.objects.filter(action="member_invitation.created")
    assert "secret" not in str(event.changes)
    assert event.changes == {"job_title": [None, "security"], "role": [None, "staff"]}
