"""Done, reopened and cancelled: who may, when, and who hears about it."""

import pytest
from django.urls import reverse

from notifications.kinds import Kind
from notifications.models import Notification
from properties.tests.test_photos import camera_photo
from tasks.models import Status, Task, TaskUpdate
from tasks.tests.conftest import PHOTOS, act


def add_photo(client, task):
    return client.post(PHOTOS, {"task": str(task.pk), "photo": camera_photo()}, format="multipart")


def status_of(task):
    return Task.objects.get(pk=task.pk).status


@pytest.mark.django_db
def test_done_needs_a_photo_of_the_work_when_asked(landlord, task, worker, client_for):
    client = client_for(worker, landlord.organisation)

    refused = act(client, task, "done")
    add_photo(client, task)
    done = act(client, task, "done")

    assert refused.json()["errors"][0]["code"] == "photo_needed"
    assert done.status_code == 201, done.json()
    assert status_of(task) == Status.DONE


@pytest.mark.django_db
def test_done_tells_who_gave_it_and_the_managers(landlord, task, worker, manager, client_for):
    Task.objects.filter(pk=task.pk).update(photo_needed=False)

    act(client_for(worker, landlord.organisation), task, "done")

    for person in (landlord.owner, manager):
        assert Notification.objects.get(recipient=person).kind == Kind.TASK_DONE
    assert not Notification.objects.filter(recipient=worker, kind=Kind.TASK_DONE).exists()


@pytest.mark.django_db
def test_reopening_needs_a_reason_and_tells_the_worker(landlord, task, worker):
    Task.objects.filter(pk=task.pk).update(status=Status.DONE)

    without_reason = act(landlord.client, task, "reopened")
    reopened = act(landlord.client, task, "reopened", "Still dirty")

    assert without_reason.json()["errors"][0]["code"] == "note_required"
    assert reopened.status_code == 201
    assert status_of(task) == Status.OPEN
    notice = Notification.objects.get(recipient=worker, kind=Kind.TASK_REOPENED)
    assert notice.values["note"] == "Still dirty"


@pytest.mark.django_db
def test_only_managers_cancel_and_the_worker_hears_it(landlord, task, worker, client_for):
    by_worker = act(client_for(worker, landlord.organisation), task, "cancelled", "Busy")
    by_owner = act(landlord.client, task, "cancelled", "Not needed")

    assert by_worker.status_code == 403
    assert by_owner.status_code == 201
    assert status_of(task) == Status.CANCELLED
    assert Notification.objects.filter(recipient=worker, kind=Kind.TASK_CANCELLED).exists()


@pytest.mark.django_db
def test_an_action_after_the_task_moved_on_is_refused(landlord, task, worker, client_for):
    act(landlord.client, task, "cancelled", "Not needed")

    response = act(client_for(worker, landlord.organisation), task, "done")

    assert response.json()["errors"][0]["code"] == "task_status_changed"


@pytest.mark.django_db
def test_photos_stop_once_the_task_is_closed(landlord, task, worker, client_for):
    act(landlord.client, task, "cancelled", "Not needed")

    response = add_photo(client_for(worker, landlord.organisation), task)

    assert response.json()["errors"][0]["code"] == "task_closed"


@pytest.mark.django_db
def test_the_history_tells_who_did_what(landlord, task, worker, client_for):
    Task.objects.filter(pk=task.pk).update(photo_needed=False)
    act(client_for(worker, landlord.organisation), task, "done")

    rows = landlord.client.get(reverse("task-update-list"), {"task": str(task.pk)}).json()

    # Newest first, as every list.
    assert [(row["kind"], row["by_name"]) for row in rows["results"]] == [
        ("done", "Eric Worker"),
        ("created", landlord.owner.full_name),
    ]
    assert TaskUpdate.objects.count() == 2
