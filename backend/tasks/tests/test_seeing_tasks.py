"""Who sees which tasks and their photos, online and on phones; and actions sent from a phone
that are never applied twice."""

import uuid

import pytest
from django.urls import reverse

from properties.tests.test_photos import camera_photo
from sync.tests.test_push import change, push
from tasks.models import Status, Task, TaskUpdate
from tasks.photos import MAX_PHOTOS
from tasks.tests.conftest import PHOTOS, TASKS, give

PULL = reverse("sync-pull")


@pytest.fixture
def two_tasks(landlord, unit, worker, add_member, make_user):
    """One task for the caretaker, one for another staff member."""
    other = add_member(landlord.organisation, "staff", make_user(full_name="Other")).user
    give(landlord.client, unit.building, worker, title="Mine")
    give(landlord.client, unit.building, other, title="Theirs")
    return other


@pytest.mark.django_db
def test_staff_see_only_the_tasks_given_to_them(landlord, two_tasks, worker, client_for):
    listed = client_for(worker, landlord.organisation).get(TASKS).json()["results"]
    pulled = client_for(worker).get(PULL, {"cursor": "0"}).json()["changes"]

    assert [row["title"] for row in listed] == ["Mine"]
    assert [row["title"] for row in pulled["tasks"]] == ["Mine"]
    assert len(pulled["task_updates"]) == 1
    owners = landlord.client.get(PULL, {"cursor": "0"}).json()["changes"]
    assert len(owners["tasks"]) == 2


@pytest.mark.django_db
def test_photo_files_reach_only_the_people_who_see_the_task(
    landlord, task, worker, two_tasks, client_for
):
    upload = client_for(worker, landlord.organisation).post(
        PHOTOS, {"task": str(task.pk), "photo": camera_photo()}, format="multipart"
    )
    url = reverse("task-photo-file", args=[upload.json()["id"]])

    assert landlord.client.get(url).status_code == 200
    assert client_for(two_tasks, landlord.organisation).get(url).status_code == 404


@pytest.mark.django_db
def test_a_task_takes_a_limited_number_of_photos(landlord, task):
    responses = [
        landlord.client.post(
            PHOTOS, {"task": str(task.pk), "photo": camera_photo()}, format="multipart"
        )
        for _ in range(MAX_PHOTOS + 1)
    ]

    assert [r.status_code for r in responses[:MAX_PHOTOS]] == [201] * MAX_PHOTOS
    assert responses[-1].json()["errors"][0]["code"] == "too_many_photos"


@pytest.mark.django_db
def test_done_sent_twice_from_a_phone_is_applied_once(landlord, task, worker, client_for):
    Task.objects.filter(pk=task.pk).update(photo_needed=False)
    phone_id = str(uuid.uuid4())
    done = change(
        "task_updates",
        "create",
        phone_id,
        fields={"task": {"value": str(task.pk)}, "kind": {"value": "done"}},
        organisation=landlord.organisation.pk,
    )
    client = client_for(worker)

    (first,) = push(client, done)
    (again,) = push(client, {**done, "id": str(uuid.uuid4())})

    assert first["status"] == again["status"] == "applied"
    assert first["record_id"] == again["record_id"]
    assert TaskUpdate.objects.filter(kind=TaskUpdate.Kind.DONE).count() == 1
    assert Task.objects.get(pk=task.pk).status == Status.DONE
