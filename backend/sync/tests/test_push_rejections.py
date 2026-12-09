import uuid

import pytest
from django.urls import reverse
from rest_framework.test import APIClient

from organisations.models import Role

PUSH_URL = reverse("sync-push")
PHONE_NOW = 1_600_000_000_000


def push(client, mutation):
    response = client.post(PUSH_URL, {"sent_at": PHONE_NOW, "mutations": [mutation]}, format="json")
    assert response.status_code == 200, response.content
    return response.json()["results"][0]


def mutation(entity, op, record_id, fields=None):
    return {
        "id": str(uuid.uuid4()),
        "entity": entity,
        "op": op,
        "record_id": str(record_id),
        "edited_at": PHONE_NOW,
        "fields": fields or {},
    }


@pytest.mark.django_db
def test_a_refused_change_returns_the_server_version_to_restore(
    make_organisation, add_member, client_for
):
    organisation, _ = make_organisation("Server name")
    staff = add_member(organisation, Role.STAFF)

    result = push(client_for(staff.user), mutation("memberships", "delete", staff.id))

    assert result["status"] == "rejected"
    assert result["error"]["code"] == "role_not_allowed"
    assert result["record_id"] == str(staff.id)
    assert result["record"]["role"] == "staff"


@pytest.mark.django_db
def test_a_refused_creation_returns_no_record(make_user, client_for):
    result = push(
        client_for(make_user()),
        mutation("memberships", "create", uuid.uuid4(), {"role": {"value": "staff"}}),
    )

    assert result["status"] == "rejected"
    assert result["record"] is None


@pytest.mark.django_db
def test_records_the_user_cannot_see_are_never_returned(make_organisation, client_for):
    other, _ = make_organisation("Someone else's")
    _, owner = make_organisation("Mine")

    result = push(client_for(owner), mutation("organisations", "update", other.id))

    assert result["error"]["code"] == "record_not_found"
    assert result["record"] is None


@pytest.mark.django_db
def test_pushing_still_needs_a_signed_in_user():
    response = APIClient().post(
        PUSH_URL,
        {"sent_at": 1, "mutations": [mutation("organisations", "update", uuid.uuid4())]},
        format="json",
    )

    assert response.status_code == 401
