"""Giving a task and changing it: owners and managers, for members of their organisation."""

import pytest
from django.urls import reverse

from audit.models import AuditEvent
from notifications.kinds import Kind
from notifications.models import Notification
from tasks.models import Status, Task, TaskUpdate
from tasks.tests.conftest import give


@pytest.mark.django_db
def test_an_owner_gives_a_task_and_the_worker_hears_it(landlord, unit, worker):
    response = give(landlord.client, unit.building, worker, unit=str(unit.pk), due_on="2027-01-08")

    assert response.status_code == 201, response.json()
    body = response.json()
    assert (body["status"], body["photo_needed"]) == ("open", True)
    assert (body["building_name"], body["unit_name"], body["assignee_name"]) == (
        unit.building.name,
        unit.name,
        "Eric Worker",
    )
    (step,) = TaskUpdate.objects.all()
    assert (step.kind, step.assignee) == (TaskUpdate.Kind.CREATED, worker)
    assert AuditEvent.objects.filter(action="task.created").count() == 1
    (notice,) = Notification.objects.filter(recipient=worker)
    assert (notice.kind, notice.values["title"]) == (Kind.TASK_ASSIGNED, "Clean the stairs")
    assert not Notification.objects.filter(recipient=landlord.owner).exists()


@pytest.mark.django_db
def test_staff_do_not_give_tasks(landlord, unit, worker, client_for):
    response = give(client_for(worker, landlord.organisation), unit.building, worker)

    assert response.status_code == 403


@pytest.mark.django_db
def test_tasks_go_to_members_of_the_organisation_only(landlord, unit, make_user):
    stranger = make_user(landlord=False)

    response = give(landlord.client, unit.building, stranger)

    assert response.status_code == 400
    assert response.json()["errors"][0]["field"] == "assignee"


@pytest.mark.django_db
def test_the_unit_must_be_in_the_building(landlord, unit, worker, make_building):
    other = make_building(landlord.organisation, name="Other block")

    response = give(landlord.client, other, worker, unit=str(unit.pk))

    assert response.json()["errors"][0]["code"] == "unit_not_in_building"


@pytest.mark.django_db
def test_a_title_is_needed(landlord, unit, worker):
    response = give(landlord.client, unit.building, worker, title="  ")

    assert response.status_code == 400


@pytest.mark.django_db
def test_changing_a_task_tells_the_worker_what_changed(landlord, task, worker):
    url = reverse("task-detail", args=[task.pk])

    landlord.client.patch(url, {"title": "Wash the stairs", "due_on": "2027-01-09"}, format="json")

    step = TaskUpdate.objects.get(kind=TaskUpdate.Kind.CHANGED)
    assert set(step.changes) == {"title", "due_on"}
    notice = Notification.objects.get(recipient=worker, kind=Kind.TASK_CHANGED)
    assert notice.values["fields"] == ["due_on", "title"]


@pytest.mark.django_db
def test_given_to_someone_else_it_is_new_for_them(landlord, task, add_member, make_user):
    other = add_member(landlord.organisation, "staff", make_user(full_name="Other")).user

    landlord.client.patch(
        reverse("task-detail", args=[task.pk]), {"assignee": str(other.pk)}, format="json"
    )

    assert Notification.objects.get(recipient=other).kind == Kind.TASK_ASSIGNED
    assert TaskUpdate.objects.get(kind=TaskUpdate.Kind.CHANGED).assignee == other


@pytest.mark.django_db
def test_a_place_with_tasks_is_archived_not_deleted(landlord, unit, worker):
    give(landlord.client, unit.building, worker, unit=str(unit.pk))

    response = landlord.client.delete(reverse("unit-detail", args=[unit.pk]))

    assert response.status_code == 400
    assert response.json()["errors"][0]["code"] == "has_tasks"
    assert Task.objects.get().status == Status.OPEN
