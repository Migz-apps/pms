import pytest
from django.urls import reverse

from organisations.models import Membership, Role
from sync.models import ChangeEvent


def recipients(event):
    return set(event.recipients.values_list("id", flat=True))


@pytest.mark.django_db
def test_everyone_involved_in_a_role_change_is_told(make_organisation, add_member, client_for):
    organisation, owner = make_organisation()
    manager = add_member(organisation, Role.MANAGER)
    staff = add_member(organisation, Role.STAFF)
    bystander = add_member(organisation, Role.STAFF)

    client_for(manager.user, organisation).patch(
        reverse("membership-detail", args=[staff.id]), {"role": Role.MANAGER}
    )

    event = ChangeEvent.objects.get(kind=ChangeEvent.Kind.UPDATED)
    assert event.entity == "memberships"
    assert event.fields == ["role"]
    assert event.actor_id == manager.user_id
    # Owners and managers, the member concerned and the person acting; not other staff.
    assert recipients(event) == {owner.id, manager.user_id, staff.user_id}
    assert bystander.user_id not in recipients(event)


@pytest.mark.django_db
def test_renaming_tells_the_owners_and_managers(make_organisation, add_member, client_for):
    organisation, owner = make_organisation()
    manager = add_member(organisation, Role.MANAGER)
    add_member(organisation, Role.STAFF)

    client_for(manager.user).patch(
        reverse("organisation-detail", args=[organisation.id]), {"name": "New name"}
    )

    event = ChangeEvent.objects.get(kind=ChangeEvent.Kind.UPDATED)
    assert event.fields == ["name"]
    assert recipients(event) == {owner.id, manager.user_id}


@pytest.mark.django_db
def test_a_removed_member_is_told(make_organisation, add_member, client_for):
    organisation, owner = make_organisation()
    staff = add_member(organisation, Role.STAFF)

    client_for(owner, organisation).delete(reverse("membership-detail", args=[staff.id]))

    event = ChangeEvent.objects.get(kind=ChangeEvent.Kind.DELETED)
    assert staff.user_id in recipients(event)
    assert not Membership.objects.filter(pk=staff.pk).exists()


@pytest.mark.django_db
def test_new_events_are_waiting_for_delivery(make_organisation, add_member, client_for):
    organisation, owner = make_organisation()
    staff = add_member(organisation, Role.STAFF)

    client_for(owner, organisation).delete(reverse("membership-detail", args=[staff.id]))

    event = ChangeEvent.objects.get(kind=ChangeEvent.Kind.DELETED)
    assert not event.changeeventrecipient_set.exclude(delivered_at=None).exists()
