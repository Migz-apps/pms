import pytest
from django.urls import reverse

from audit.models import AuditEvent
from notifications.kinds import Kind
from notifications.models import Notification
from organisations.models import BuildingAssignment, Membership, Role
from properties.models import Building


def buildings_url(membership):
    return reverse("membership-buildings", args=[membership.id])


def assigned(membership):
    return set(
        BuildingAssignment.objects.filter(membership=membership).values_list("building", flat=True)
    )


@pytest.fixture
def place(make_organisation, add_member, client_for):
    """An organisation with two buildings, a staff member and the owner's client."""
    organisation, owner = make_organisation()
    first = Building.objects.create(organisation=organisation, name="First", address="KG 1")
    second = Building.objects.create(organisation=organisation, name="Second", address="KG 2")
    staff = add_member(organisation, Role.STAFF)
    return organisation, client_for(owner, organisation), staff, first, second


@pytest.mark.django_db
def test_the_owner_sets_a_staff_members_buildings(place):
    _, owner, staff, first, second = place

    response = owner.put(buildings_url(staff), {"buildings": [str(first.pk)]}, format="json")
    owner.put(buildings_url(staff), {"buildings": [str(second.pk)]}, format="json")

    assert response.status_code == 204
    assert assigned(staff) == {second.pk}
    notices = Notification.objects.filter(recipient=staff.user, kind=Kind.MEMBERSHIP_CHANGED)
    assert [notice.values["change"] for notice in notices] == ["buildings_changed"] * 2
    assert AuditEvent.objects.filter(action="membership.buildings_changed").count() == 2


@pytest.mark.django_db
def test_a_change_of_buildings_counts_as_a_membership_change(place):
    _, owner, staff, first, _ = place
    before = Membership.objects.get(pk=staff.pk).updated_at

    owner.put(buildings_url(staff), {"buildings": [str(first.pk)]}, format="json")

    # The membership is saved again, so the next pull asks the phone to start again.
    assert Membership.objects.get(pk=staff.pk).updated_at > before


@pytest.mark.django_db
def test_the_same_buildings_change_nothing(place):
    _, owner, staff, first, _ = place
    owner.put(buildings_url(staff), {"buildings": [str(first.pk)]}, format="json")

    owner.put(buildings_url(staff), {"buildings": [str(first.pk)]}, format="json")

    assert AuditEvent.objects.filter(action="membership.buildings_changed").count() == 1


@pytest.mark.django_db
def test_only_staff_have_buildings_and_only_managers_set_them(
    place, add_member, client_for, make_organisation
):
    organisation, owner, staff, first, _ = place
    manager = add_member(organisation, Role.MANAGER)
    other, _ = make_organisation(name="Other")
    foreign = Building.objects.create(organisation=other, name="Theirs", address="KG 3")
    body = {"buildings": [str(first.pk)]}

    for_manager = owner.put(buildings_url(manager), body, format="json")
    by_staff = client_for(staff.user, organisation).put(buildings_url(staff), body, format="json")
    elsewhere = owner.put(buildings_url(staff), {"buildings": [str(foreign.pk)]}, format="json")

    assert for_manager.json()["errors"][0]["code"] == "not_staff"
    assert by_staff.status_code == 403
    assert elsewhere.status_code == 400
    assert assigned(staff) == set()


@pytest.mark.django_db
def test_staff_list_only_their_buildings(place, client_for):
    organisation, owner, staff, first, _ = place
    owner.put(buildings_url(staff), {"buildings": [str(first.pk)]}, format="json")

    listed = client_for(staff.user, organisation).get(reverse("building-list")).json()

    assert [row["name"] for row in listed["results"]] == ["First"]
