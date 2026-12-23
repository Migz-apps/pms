import pytest
from django.urls import reverse

from maintenance.tests import conftest as repair_fixtures
from organisations.models import Role
from tasks.models import Task

# The organisation and property fixtures, shared with these tests.
make_user = repair_fixtures.make_user
make_organisation = repair_fixtures.make_organisation
add_member = repair_fixtures.add_member
client_for = repair_fixtures.client_for
landlord = repair_fixtures.landlord
make_building = repair_fixtures.make_building
make_unit = repair_fixtures.make_unit
unit = repair_fixtures.unit
manager = repair_fixtures.manager

TASKS = reverse("task-list")
ACT = reverse("task-update-list")
PHOTOS = reverse("task-photo-list")


@pytest.fixture
def worker(landlord, add_member, make_user):
    """A caretaker of the landlord's organisation."""
    return add_member(landlord.organisation, Role.STAFF, make_user(full_name="Eric Worker")).user


def give(client, building, assignee, **fields):
    body = {"building": str(building.pk), "title": "Clean the stairs", "assignee": str(assignee.pk)}
    return client.post(TASKS, {**body, **fields}, format="json")


@pytest.fixture
def task(landlord, unit, worker):
    """A task the owner gave the caretaker, needing a photo of the work."""
    response = give(landlord.client, unit.building, worker, due_on="2027-01-08")
    assert response.status_code == 201, response.json()
    return Task.objects.get(pk=response.json()["id"])


def act(client, task, kind, note=""):
    return client.post(ACT, {"task": str(task.pk), "kind": kind, "note": note}, format="json")
