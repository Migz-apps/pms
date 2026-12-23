import time
import uuid
from datetime import timedelta

import pytest
from django.urls import reverse
from django.utils import timezone

from audit.models import AuditEvent
from organisations.models import Membership, Organisation, Role
from properties.models import Building
from sync.conflicts import edit_time
from sync.models import ChangeEvent, SyncTombstone

PUSH_URL = reverse("sync-push")
# The phone's own clock: deliberately far from the server's, which must not matter.
PHONE_NOW = 1_600_000_000_000
MINUTE = 60_000


def change(entity, op, record_id, *, fields=None, minutes_ago=1, organisation=None, change_id=None):
    mutation = {
        "id": str(change_id or uuid.uuid4()),
        "entity": entity,
        "op": op,
        "record_id": str(record_id),
        "edited_at": PHONE_NOW - minutes_ago * MINUTE,
        "fields": fields or {},
    }
    if organisation is not None:
        mutation["organisation"] = str(organisation)
    return mutation


def push(client, *mutations, sent_at=PHONE_NOW):
    response = client.post(
        PUSH_URL, {"sent_at": sent_at, "mutations": list(mutations)}, format="json"
    )
    assert response.status_code == 200, response.content
    return response.json()["results"]


def new_organisation(name="Offline flats"):
    return change(
        "organisations",
        "create",
        uuid.uuid4(),
        fields={"name": {"value": name}, "country": {"value": "RW"}},
    )


@pytest.mark.django_db
def test_record_created_offline_gets_its_real_id_from_the_server(make_user, client_for):
    user = make_user()
    mutation = new_organisation()

    (result,) = push(client_for(user), mutation)

    assert result["status"] == "applied"
    assert result["temp_id"] == mutation["record_id"]
    assert result["record_id"] != mutation["record_id"]
    organisation = Organisation.objects.get(pk=result["record_id"])
    assert Membership.objects.get(organisation=organisation).user == user
    assert result["record"]["role"] == "owner"
    assert AuditEvent.objects.filter(action="organisation.created").count() == 1


@pytest.mark.django_db
def test_later_changes_may_refer_to_a_temporary_id(make_user, client_for):
    create = new_organisation()
    add = change(
        "buildings",
        "create",
        uuid.uuid4(),
        fields={"name": {"value": "Heights"}, "address": {"value": "KG 7 Ave"}},
        organisation=create["record_id"],
    )

    created, added = push(client_for(make_user()), create, add)

    assert added["status"] == "applied", added
    assert Building.objects.get(pk=added["record_id"]).organisation_id == uuid.UUID(
        created["record_id"]
    )


@pytest.mark.django_db
def test_resending_a_batch_applies_nothing_twice(make_user, client_for):
    client = client_for(make_user())
    mutation = new_organisation()

    first = push(client, mutation)
    again = push(client, mutation)

    assert again == first
    assert Organisation.objects.count() == 1


@pytest.mark.django_db
def test_a_change_id_cannot_be_reused_for_another_change(make_user, client_for):
    client = client_for(make_user())
    first = new_organisation()
    push(client, first)

    (result,) = push(client, {**new_organisation("Other"), "id": first["id"]})

    assert result["status"] == "rejected"
    assert result["error"]["code"] == "idempotency_key_reused"


@pytest.fixture
def existing_organisation(make_organisation):
    """An organisation created three hours ago, before any offline edit in these tests (an
    edit made before a record existed is refused, as it should be)."""
    organisation, owner = make_organisation()
    Organisation.objects.filter(pk=organisation.pk).update(
        created_at=timezone.now() - timedelta(hours=3)
    )
    organisation.refresh_from_db()
    return organisation, owner


def rename(organisation, value, *, base="Kigali Homes", minutes_ago=1):
    return change(
        "organisations",
        "update",
        organisation.id,
        fields={"name": {"value": value, "base": base}},
        minutes_ago=minutes_ago,
    )


@pytest.mark.django_db
def test_offline_edit_is_applied_when_nothing_newer_happened(existing_organisation, client_for):
    organisation, owner = existing_organisation

    (result,) = push(client_for(owner), rename(organisation, "Renamed offline", minutes_ago=10))

    assert result["status"] == "applied"
    organisation.refresh_from_db()
    assert organisation.name == "Renamed offline"
    ten_minutes_ago = int(time.time() * 1000) - 10 * MINUTE
    assert abs(organisation.field_changed_at["name"] - ten_minutes_ago) < 5_000


@pytest.mark.django_db
def test_offline_edit_older_than_an_online_change_loses(existing_organisation, client_for):
    organisation, owner = existing_organisation
    organisation.name = "Renamed online just now"
    organisation.save()

    (result,) = push(client_for(owner), rename(organisation, "Offline", minutes_ago=60))

    assert result["status"] == "conflict"
    assert result["refused_fields"] == ["name"]
    assert result["record"]["name"] == "Renamed online just now"
    rejected = ChangeEvent.objects.get(kind=ChangeEvent.Kind.REJECTED)
    assert list(rejected.recipients.all()) == [owner]


@pytest.mark.django_db
def test_offline_edit_newer_than_an_online_change_wins(existing_organisation, client_for):
    organisation, owner = existing_organisation
    two_hours_ago = int(time.time() * 1000) - 120 * MINUTE
    with edit_time(two_hours_ago):
        organisation.name = "Renamed online two hours ago"
        organisation.save()

    (result,) = push(client_for(owner), rename(organisation, "Offline", minutes_ago=60))

    assert result["status"] == "applied"


@pytest.mark.django_db
def test_doubtful_phone_timing_never_overrides_another_change(existing_organisation, client_for):
    organisation, owner = existing_organisation
    organisation.name = "Changed by someone else"
    organisation.save()
    # Edited "after" it was sent: the phone's clock was changed in between.
    doubtful = rename(organisation, "Offline", minutes_ago=-30)

    (result,) = push(client_for(owner), doubtful)

    assert result["status"] == "conflict"


@pytest.mark.django_db
def test_roles_are_server_wins(make_organisation, add_member, client_for):
    organisation, owner = make_organisation()
    staff = add_member(organisation, Role.STAFF)
    client = client_for(owner)

    def role_change(value, base):
        return change(
            "memberships", "update", staff.id, fields={"role": {"value": value, "base": base}}
        )

    (stale,) = push(client, role_change("owner", base="manager"))
    (current,) = push(client, role_change("manager", base="staff"))

    assert stale["status"] == "conflict"
    assert current["status"] == "applied"
    staff.refresh_from_db()
    assert staff.role == Role.MANAGER


@pytest.mark.django_db
def test_offline_changes_follow_the_same_permissions(existing_organisation, add_member, client_for):
    organisation, _ = existing_organisation
    staff = add_member(organisation, Role.STAFF)

    (result,) = push(client_for(staff.user), rename(organisation, "Mine now"))

    assert result["status"] == "rejected"
    assert result["error"]["code"] == "role_not_allowed"


@pytest.mark.django_db
def test_member_removed_offline(make_organisation, add_member, client_for):
    organisation, owner = make_organisation()
    staff = add_member(organisation, Role.STAFF)

    (result,) = push(client_for(owner), change("memberships", "delete", staff.id))

    assert result["status"] == "applied"
    assert result["deleted"] is True
    assert SyncTombstone.objects.filter(record_id=str(staff.id)).exists()


@pytest.mark.django_db
@pytest.mark.parametrize(
    ("mutation_for", "code"),
    [
        (lambda org: change("organisations", "delete", org.id), "not_supported_offline"),
        (
            lambda org: change(
                "organisations", "update", org.id, fields={"country": {"value": "KE"}}
            ),
            "validation_error",
        ),
        (lambda org: change("organisations", "update", uuid.uuid4()), "record_not_found"),
        (
            lambda org: change(
                "memberships", "create", uuid.uuid4(), fields={"role": {"value": "staff"}}
            ),
            "validation_error",
        ),
    ],
)
def test_changes_that_cannot_apply_are_rejected_one_by_one(
    mutation_for, code, existing_organisation, client_for
):
    organisation, owner = existing_organisation

    rejected, applied = push(
        client_for(owner), mutation_for(organisation), rename(organisation, "Still works")
    )

    assert rejected["status"] == "rejected"
    assert rejected["error"]["code"] == code
    assert applied["status"] == "applied"


@pytest.mark.django_db
def test_malformed_batches_are_refused(make_user, client_for):
    response = client_for(make_user()).post(PUSH_URL, {"sent_at": 1}, format="json")

    assert response.status_code == 400
    assert response.json()["code"] == "validation_error"
