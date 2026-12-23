import datetime

import pytest
from django.urls import reverse
from django.utils import timezone

from notifications.kinds import Kind
from notifications.models import Notification
from organisations.models import BuildingAssignment, MemberInvitation, Membership, Role
from properties.models import Building

MINE = reverse("my-invitation-list")


def accept_url(invitation_id):
    return reverse("my-invitation-accept", args=[invitation_id])


@pytest.fixture
def invited(make_organisation, make_user, client_for):
    """A staff invitation with one building, for an account signed in by phone."""
    organisation, owner = make_organisation()
    building = Building.objects.create(organisation=organisation, name="Heights", address="KG 1")
    person = make_user(landlord=False, phone="+250788999111", email="aline@example.com")
    body = (
        client_for(owner, organisation)
        .post(
            reverse("member-invitation-list"),
            {
                "contact": "0788 999 111",
                "role": Role.STAFF,
                "job_title": "cleaner",
                "buildings": [str(building.pk)],
            },
            format="json",
        )
        .json()
    )
    return organisation, owner, building, person, client_for(person), body["id"]


@pytest.mark.django_db
def test_the_person_sees_who_invites_them_but_not_the_contact(invited, make_user, client_for):
    organisation, _, _, _, person_client, invitation_id = invited

    (row,) = person_client.get(MINE).json()["results"]

    assert row["id"] == invitation_id
    assert row["organisation_name"] == organisation.name
    assert (row["role"], row["job_title"]) == ("staff", "cleaner")
    assert "contact" not in row
    assert client_for(make_user(landlord=False)).get(MINE).json()["results"] == []


@pytest.mark.django_db
def test_an_email_invitation_reaches_the_account_with_that_email(
    make_organisation, make_user, client_for
):
    organisation, owner = make_organisation()
    person = make_user(landlord=False, email="aline@example.com")
    client_for(owner, organisation).post(
        reverse("member-invitation-list"), {"contact": "ALINE@example.com", "role": "manager"}
    )

    assert len(client_for(person).get(MINE).json()["results"]) == 1


@pytest.mark.django_db
def test_accepting_makes_them_a_member_with_their_buildings(invited):
    organisation, owner, building, person, person_client, invitation_id = invited

    response = person_client.post(accept_url(invitation_id))

    assert response.status_code == 204
    membership = Membership.objects.get(organisation=organisation, user=person)
    assert (membership.role, membership.job_title) == ("staff", "cleaner")
    assert list(
        BuildingAssignment.objects.filter(membership=membership).values_list("building", flat=True)
    ) == [building.pk]
    assert person_client.get(MINE).json()["results"] == []
    assert Notification.objects.get(recipient=owner).kind == Kind.MEMBER_JOINED


@pytest.mark.django_db
def test_someone_else_cannot_accept_it(invited, make_user, client_for):
    _, _, _, _, _, invitation_id = invited

    response = client_for(make_user(landlord=False)).post(accept_url(invitation_id))

    assert response.status_code == 404
    assert response.json()["code"] == "invitation_not_found"


@pytest.mark.django_db
def test_expired_or_unknown_invitations_cannot_be_accepted(invited):
    _, _, _, _, person_client, invitation_id = invited
    MemberInvitation.objects.filter(pk=invitation_id).update(
        expires_at=timezone.now() - datetime.timedelta(minutes=1)
    )

    assert person_client.post(accept_url(invitation_id)).status_code == 404
    assert person_client.post(accept_url("not-an-id")).status_code == 404


@pytest.mark.django_db
def test_declining_leaves_them_out_and_the_team_sees_it(invited, client_for):
    organisation, owner, _, person, person_client, invitation_id = invited

    response = person_client.post(reverse("my-invitation-decline", args=[invitation_id]))

    assert response.status_code == 204
    assert not Membership.objects.filter(user=person).exists()
    (row,) = (
        client_for(owner, organisation).get(reverse("member-invitation-list")).json()["results"]
    )
    assert row["status"] == "declined"


@pytest.mark.django_db
def test_an_existing_member_cannot_accept_again(invited, add_member):
    organisation, _, _, person, person_client, invitation_id = invited
    add_member(organisation, Role.MANAGER, user=person)

    response = person_client.post(accept_url(invitation_id))

    assert response.status_code == 400
    assert response.json()["errors"][0]["code"] == "already_member"
