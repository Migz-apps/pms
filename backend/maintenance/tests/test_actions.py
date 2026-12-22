"""Acting on a repair: who may do what, and what each action needs."""

import pytest
from django.db import connection
from django.db.utils import InternalError, ProgrammingError
from django.urls import reverse

from maintenance.models import RepairUpdate, Status
from maintenance.tests.conftest import act, tenant_act


@pytest.mark.django_db
def test_a_repair_from_report_to_confirmation(landlord, repair, staff, renter, client_for):
    staff_client = client_for(staff, landlord.organisation)

    assert act(landlord.client, repair, "assigned", assignee=str(staff.pk)).status_code == 201
    assert act(staff_client, repair, "started").status_code == 201
    assert act(staff_client, repair, "done", note="New washer fitted.").status_code == 201
    response = tenant_act(client_for(renter), repair, "confirmed", rating=5, note="Thank you")

    assert response.status_code == 201, response.json()
    assert response.json()["status"] == Status.CONFIRMED
    repair.refresh_from_db()
    assert (repair.assignee, repair.rating, repair.rating_comment) == (staff, 5, "Thank you")
    assert list(repair.updates.values_list("kind", flat=True)) == [
        "reported",
        "assigned",
        "started",
        "done",
        "confirmed",
    ]


@pytest.mark.django_db
def test_an_outside_worker_is_named_with_their_phone(landlord, repair):
    response = act(
        landlord.client,
        repair,
        "assigned",
        worker_name="Claude the plumber",
        worker_phone="0788123456",
    )

    assert response.status_code == 201, response.json()
    repair.refresh_from_db()
    assert repair.worker_name == "Claude the plumber"
    assert repair.worker_phone == "+250788123456"
    assert repair.status == Status.ASSIGNED


@pytest.mark.django_db
def test_assigning_needs_exactly_one_person(landlord, repair, staff):
    both = act(landlord.client, repair, "assigned", assignee=str(staff.pk), worker_name="Claude")
    neither = act(landlord.client, repair, "assigned")

    for response in (both, neither):
        assert response.status_code == 400
        assert response.json()["errors"][0]["code"] == "one_assignee_required"


@pytest.mark.django_db
def test_only_members_are_assigned(landlord, repair, renter):
    response = act(landlord.client, repair, "assigned", assignee=str(renter.pk))

    assert response.status_code == 400


@pytest.mark.django_db
def test_not_fixed_sends_the_repair_back_with_the_reason(landlord, repair, renter, client_for):
    act(landlord.client, repair, "done")
    tenant = client_for(renter)

    assert tenant_act(tenant, repair, "not_fixed").status_code == 400
    response = tenant_act(tenant, repair, "not_fixed", note="Still leaking.")

    assert response.json()["status"] == Status.IN_PROGRESS


@pytest.mark.django_db
def test_the_tenant_cancels_only_before_work_starts(landlord, repair, renter, client_for):
    act(landlord.client, repair, "started")

    response = tenant_act(client_for(renter), repair, "cancelled", note="Fixed it myself.")

    assert response.status_code == 400
    assert response.json()["errors"][0]["code"] == "repair_status_changed"


@pytest.mark.django_db
def test_owners_and_managers_cancel_with_a_reason(landlord, repair):
    assert act(landlord.client, repair, "cancelled").status_code == 400
    assert act(landlord.client, repair, "cancelled", note="Reported twice.").status_code == 201

    repair.refresh_from_db()
    assert repair.status == Status.CANCELLED
    assert act(landlord.client, repair, "note", note="Too late").status_code == 400


@pytest.mark.django_db
def test_staff_work_only_on_repairs_assigned_to_them(landlord, repair, staff, client_for):
    staff_client = client_for(staff, landlord.organisation)

    refused = act(staff_client, repair, "started")
    assert refused.status_code == 403
    assert refused.json()["code"] == "repair_action_not_allowed"
    act(landlord.client, repair, "assigned", worker_name="Claude")
    assert act(staff_client, repair, "started").status_code == 403


@pytest.mark.django_db
def test_a_staff_member_once_assigned_keeps_seeing_the_repair(landlord, repair, staff, client_for):
    act(landlord.client, repair, "assigned", assignee=str(staff.pk))
    act(landlord.client, repair, "assigned", worker_name="Claude")
    staff_client = client_for(staff, landlord.organisation)

    listed = staff_client.get(reverse("repair-list")).json()["results"]

    assert [item["id"] for item in listed] == [str(repair.pk)]
    assert act(staff_client, repair, "started").status_code == 403


@pytest.mark.django_db
def test_managers_change_the_details_and_the_change_is_kept(landlord, repair, staff, client_for):
    detail = reverse("repair-detail", args=[repair.pk])

    response = landlord.client.patch(detail, {"urgency": "emergency"}, format="json")

    assert response.status_code == 200, response.json()
    change = repair.updates.get(kind=RepairUpdate.Kind.CHANGED)
    assert change.changes == {"urgency": ["urgent", "emergency"]}
    act(landlord.client, repair, "assigned", assignee=str(staff.pk))
    refused = client_for(staff, landlord.organisation).patch(
        detail, {"urgency": "normal"}, format="json"
    )
    assert refused.status_code == 403


@pytest.mark.django_db
def test_a_repairs_history_cannot_be_changed(repair):
    update = repair.updates.get()
    with pytest.raises((InternalError, ProgrammingError)), connection.cursor() as cursor:
        cursor.execute(
            "UPDATE maintenance_repairupdate SET note = 'edited' WHERE id = %s", [update.pk]
        )
