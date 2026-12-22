"""Who hears about repairs: every action tells the people it concerns, never the person who
did it, and each notification also goes out as a push."""

import pytest
from django.urls import reverse

from maintenance.tests import conftest as repair_fixtures
from maintenance.tests.conftest import act, offline_action, tenant_act
from notifications.kinds import CATEGORY_OF, Category, Kind
from notifications.models import NotificationDelivery
from notifications.tests.conftest import inbox, kinds
from organisations.models import Role
from sync.tests.test_push import push

# A repair the tenant reported, and a staff member to fix it.
repair = repair_fixtures.repair
staff = repair_fixtures.staff


@pytest.mark.django_db
def test_a_new_request_reaches_owners_and_managers_with_a_push(manager, repair, renter, landlord):
    (owner_news,) = inbox(landlord.owner, Kind.REPAIR_REPORTED)

    assert kinds(manager) == [Kind.REPAIR_REPORTED]
    assert kinds(renter) == []
    assert CATEGORY_OF[owner_news.kind] == Category.REPAIRS
    assert owner_news.values["place"] == "Kigali Heights · A1"
    assert owner_news.values["audience"] == "manager"
    assert (owner_news.target_entity, owner_news.target_id) == ("repair_requests", str(repair.pk))
    assert NotificationDelivery.objects.filter(
        notification=owner_news, channel=NotificationDelivery.Channel.PUSH
    ).exists()


@pytest.mark.django_db
def test_a_problem_logged_for_a_tenant_tells_the_tenant(landlord, unit, lease, renter):
    body = {
        "building": str(unit.building_id),
        "unit": str(unit.pk),
        "category": "water",
        "description": "Leak",
    }
    landlord.client.post(reverse("repair-list"), body, format="json")

    (news,) = inbox(renter, Kind.REPAIR_REPORTED)
    assert news.values["audience"] == "tenant"
    assert kinds(landlord.owner) == []


@pytest.mark.django_db
def test_assigning_tells_the_worker_the_tenant_and_whoever_had_it(
    repair, landlord, staff, renter, add_member
):
    other = add_member(landlord.organisation, Role.STAFF).user
    act(landlord.client, repair, "assigned", assignee=str(staff.pk))
    act(landlord.client, repair, "assigned", assignee=str(other.pk))

    audiences = [news.values["audience"] for news in inbox(staff, Kind.REPAIR_ASSIGNED)]
    assert audiences == ["worker", "previous"]
    first, _ = inbox(renter, Kind.REPAIR_ASSIGNED)
    assert first.values["assignee_name"] == "Jean Staff"
    assert kinds(landlord.owner) == [Kind.REPAIR_REPORTED]


@pytest.mark.django_db
def test_work_done_asks_the_tenant_and_the_answer_reaches_the_worker(
    repair, landlord, staff, renter, manager, client_for
):
    act(landlord.client, repair, "assigned", assignee=str(staff.pk))
    act(client_for(staff, landlord.organisation), repair, "done")
    tenant_act(client_for(renter), repair, "confirmed", rating=4)

    assert inbox(renter, Kind.REPAIR_DONE)[0].values["audience"] == "tenant"
    assert inbox(manager, Kind.REPAIR_DONE)
    (confirmed,) = inbox(staff, Kind.REPAIR_CONFIRMED)
    assert confirmed.values["rating"] == 4
    assert inbox(manager, Kind.REPAIR_CONFIRMED)
    assert Kind.REPAIR_DONE not in kinds(staff)


@pytest.mark.django_db
def test_notes_and_cancellations_reach_everyone_involved(
    repair, landlord, staff, renter, manager, client_for
):
    act(landlord.client, repair, "assigned", assignee=str(staff.pk))
    tenant_act(client_for(renter), repair, "note", note="Please come after 5 pm.")

    for person in (landlord.owner, manager, staff):
        (note,) = inbox(person, Kind.REPAIR_NOTE)
        assert note.values["note"] == "Please come after 5 pm."
    assert inbox(renter, Kind.REPAIR_NOTE) == []

    act(landlord.client, repair, "cancelled", note="Fixed by the neighbour's plumber.")
    for person in (manager, staff, renter):
        assert inbox(person, Kind.REPAIR_CANCELLED)
    assert inbox(landlord.owner, Kind.REPAIR_CANCELLED) == []


@pytest.mark.django_db
def test_an_action_refused_after_going_offline_is_reported_to_its_author_once(
    repair, landlord, staff, manager, client_for
):
    act(landlord.client, repair, "assigned", assignee=str(staff.pk))
    act(client_for(manager, landlord.organisation), repair, "cancelled", note="Duplicate.")
    done = offline_action(repair, "done", note="Washer replaced.")
    staff_client = client_for(staff)

    push(staff_client, done)
    push(staff_client, done)

    (refused,) = inbox(staff, Kind.REPAIR_ACTION_REFUSED)
    assert (refused.values["action"], refused.values["note"]) == ("done", "Washer replaced.")
    assert refused.values["status"] == "cancelled"
    assert (refused.target_entity, refused.target_id) == ("repair_requests", str(repair.pk))
    assert inbox(landlord.owner, Kind.REPAIR_ACTION_REFUSED) == []
