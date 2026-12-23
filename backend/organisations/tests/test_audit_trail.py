import pytest
from django.urls import reverse

from accounts.models import User
from audit.models import AuditEvent
from organisations.models import Membership, Role


def events(action):
    return list(AuditEvent.objects.filter(action=action))


@pytest.mark.django_db
def test_creating_an_organisation_is_audited(make_user, client_for):
    user = make_user()

    body = (
        client_for(user)
        .post(reverse("organisation-list"), {"name": "Flats", "country": "RW"})
        .json()
    )

    (created,) = events("organisation.created")
    assert created.actor_id == user.id
    assert str(created.organisation_id) == body["id"]
    assert created.changes == {"country": [None, "RW"], "name": [None, "Flats"]}
    (owner_added,) = events("membership.created")
    assert owner_added.changes == {"role": [None, "owner"], "user": [None, str(user.id)]}


@pytest.mark.django_db
def test_renaming_is_audited_only_when_the_name_changes(make_organisation, client_for):
    organisation, owner = make_organisation("Old name")
    client = client_for(owner)
    url = reverse("organisation-detail", args=[organisation.id])

    client.patch(url, {"name": "Old name"})
    client.patch(url, {"name": "New name"})

    (updated,) = events("organisation.updated")
    assert updated.changes == {"name": ["Old name", "New name"]}
    assert updated.target_id == str(organisation.id)


@pytest.mark.django_db
def test_member_changes_are_audited(make_organisation, make_user, client_for):
    organisation, owner = make_organisation()
    newcomer = make_user()
    client = client_for(owner, organisation)

    invitation = client.post(
        reverse("member-invitation-list"), {"contact": newcomer.phone, "role": Role.STAFF}
    ).json()
    client_for(newcomer).post(reverse("my-invitation-accept", args=[invitation["id"]]))
    membership = Membership.objects.get(organisation=organisation, user=newcomer)
    url = reverse("membership-detail", args=[membership.id])
    client.patch(url, {"role": Role.MANAGER})
    client.delete(url)

    (added,) = events("membership.created")
    (changed,) = events("membership.role_changed")
    (removed,) = events("membership.deleted")
    assert added.changes == {"role": [None, "staff"], "user": [None, str(newcomer.id)]}
    assert changed.changes == {"role": ["staff", "manager"]}
    assert removed.changes == {"role": ["manager", None], "user": [str(newcomer.id), None]}
    assert added.target_id == changed.target_id == removed.target_id == str(membership.id)
    assert {e.organisation_id for e in (added, changed, removed)} == {organisation.id}
    # The newcomer joined by accepting; the owner changed and removed them.
    assert (added.actor_id, changed.actor_id, removed.actor_id) == (newcomer.id, owner.id, owner.id)


@pytest.mark.django_db
def test_refused_changes_leave_no_audit_event(make_organisation, client_for):
    organisation, owner = make_organisation()
    owner_membership = Membership.objects.get(organisation=organisation, user=owner)
    url = reverse("membership-detail", args=[owner_membership.id])

    response = client_for(owner, organisation).delete(url)

    assert response.status_code == 400
    assert not AuditEvent.objects.exists()


@pytest.fixture
def superuser_client(client):
    superuser = User.objects.create_superuser(
        phone="+250722000001", password="a-long-test-password"
    )
    client.force_login(superuser)
    return client


@pytest.mark.django_db
def test_admin_shows_organisations_but_cannot_change_them(make_organisation, superuser_client):
    organisation, _ = make_organisation()
    change_url = reverse("admin:organisations_organisation_change", args=[organisation.id])

    assert superuser_client.get(change_url).status_code == 200
    assert superuser_client.post(change_url, {"name": "Renamed"}).status_code == 403
    assert superuser_client.get(reverse("admin:organisations_membership_add")).status_code == 403
