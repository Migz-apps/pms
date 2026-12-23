"""Query counts of the task lists, measured with three rows of everything: a query made once
per row shows up as a higher count."""

import pytest
from django.urls import reverse

from properties.tests.test_photos import camera_photo
from tasks.tests.conftest import PHOTOS, TASKS, give

ROWS = 3


@pytest.fixture
def three_tasks(landlord, unit, worker):
    for number in range(ROWS):
        task = give(landlord.client, unit.building, worker, title=f"Task {number}").json()
        landlord.client.post(
            PHOTOS, {"task": task["id"], "photo": camera_photo()}, format="multipart"
        )


@pytest.mark.django_db
def test_tasks_list(landlord, three_tasks, django_assert_num_queries):
    # The caller's membership, then the tasks with their places and people.
    with django_assert_num_queries(2):
        response = landlord.client.get(TASKS)

    assert len(response.json()["results"]) == ROWS


@pytest.mark.django_db
def test_task_history_list(landlord, three_tasks, django_assert_num_queries):
    with django_assert_num_queries(2):
        response = landlord.client.get(reverse("task-update-list"))

    assert len(response.json()["results"]) == ROWS


@pytest.mark.django_db
def test_task_photos_list(landlord, three_tasks, django_assert_num_queries):
    with django_assert_num_queries(2):
        response = landlord.client.get(PHOTOS)

    assert len(response.json()["results"]) == ROWS
