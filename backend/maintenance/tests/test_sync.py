"""Repairs on phones: who receives which, and actions made offline."""

import pytest
from django.urls import reverse

from maintenance.models import RepairUpdate, Status
from maintenance.tests.conftest import act, offline_action
from sync.tests.test_push import push


def pulled(client, entity):
    changes = client.get(reverse("sync-pull"), {"cursor": "0"}).json()["changes"]
    return {row["id"] for row in changes[entity]}


@pytest.mark.django_db
def test_owners_receive_every_repair_and_staff_only_theirs(
    landlord, repair, staff, make_building, client_for
):
    common = landlord.client.post(
        reverse("repair-list"),
        {
            "building": str(make_building(landlord.organisation, name="Block B").pk),
            "category": "security",
            "description": "Gate lock broken",
        },
        format="json",
    ).json()
    act(landlord.client, repair, "assigned", assignee=str(staff.pk))
    staff_client = client_for(staff)

    assert pulled(client_for(landlord.owner), "repair_requests") == {str(repair.pk), common["id"]}
    assert pulled(staff_client, "repair_requests") == {str(repair.pk)}
    staff_updates = pulled(staff_client, "repair_updates")
    assert staff_updates == {str(pk) for pk in repair.updates.values_list("pk", flat=True)}


@pytest.mark.django_db
def test_tenants_receive_no_repairs_through_sync(repair, renter, client_for):
    assert pulled(client_for(renter), "repair_requests") == set()


@pytest.mark.django_db
def test_an_action_made_offline_is_applied_once(landlord, repair, client_for):
    mutation = offline_action(repair, "started")
    again = offline_action(repair, "started", record_id=mutation["record_id"])

    first, second = (
        push(client_for(landlord.owner), mutation),
        push(client_for(landlord.owner), again),
    )

    assert first[0]["status"] == second[0]["status"] == "applied"
    assert first[0]["record_id"] == second[0]["record_id"]
    assert repair.updates.filter(kind=RepairUpdate.Kind.STARTED).count() == 1
    repair.refresh_from_db()
    assert repair.status == Status.IN_PROGRESS


@pytest.mark.django_db
def test_an_action_made_offline_after_the_repair_moved_on_is_refused(landlord, repair, client_for):
    act(landlord.client, repair, "cancelled", note="Reported twice.")

    (result,) = push(client_for(landlord.owner), offline_action(repair, "done"))

    assert result["status"] == "rejected"
    assert result["error"]["errors"][0]["code"] == "repair_status_changed"
    assert not repair.updates.filter(kind=RepairUpdate.Kind.DONE).exists()
