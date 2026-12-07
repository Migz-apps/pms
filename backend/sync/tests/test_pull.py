import pytest
from django.db import connection
from django.urls import reverse
from rest_framework.test import APIClient

from organisations.models import Organisation, Role
from sync.pull import changed_rows, snapshot_bounds

PULL_URL = reverse("sync-pull")


def pull(client, cursor="0"):
    response = client.get(PULL_URL, {"cursor": cursor})
    assert response.status_code == 200, response.content
    return response.json()


@pytest.mark.django_db
def test_first_pull_sends_everything_the_user_may_see(make_organisation, add_member, client_for):
    mine, owner = make_organisation("Mine")
    staff = add_member(mine, Role.STAFF)
    other, _ = make_organisation("Other")

    body = pull(client_for(owner))

    assert "RW" in [country["code"] for country in body["changes"]["countries"]]
    assert [org["id"] for org in body["changes"]["organisations"]] == [str(mine.id)]
    assert body["changes"]["organisations"][0]["role"] == "owner"
    member_ids = {m["id"] for m in body["changes"]["memberships"]}
    assert str(staff.id) in member_ids
    assert not member_ids & {str(m.id) for m in other.memberships.all()}
    assert body["access"] == {"organisation_ids": [str(mine.id)]}
    assert body["has_more"] is False
    assert body["cursor"].isdigit()


@pytest.mark.django_db
def test_deletions_reach_the_phone(make_organisation, add_member, client_for):
    organisation, owner = make_organisation()
    staff = add_member(organisation, Role.STAFF)
    staff_id = str(staff.id)
    staff.delete()

    body = pull(client_for(owner))

    assert staff_id in body["deleted"]["memberships"]


@pytest.mark.django_db
def test_a_removed_member_loses_access(make_organisation, add_member, client_for):
    organisation, _ = make_organisation()
    staff = add_member(organisation, Role.STAFF)
    user = staff.user
    staff.delete()

    body = pull(client_for(user))

    assert body["access"] == {"organisation_ids": []}
    assert body["changes"]["organisations"] == []


@pytest.mark.django_db
def test_cursor_must_be_a_number(make_user, client_for):
    response = client_for(make_user()).get(PULL_URL, {"cursor": "abc"})

    assert response.status_code == 400
    assert response.json()["errors"][0]["code"] == "invalid_cursor"


@pytest.mark.django_db
def test_signed_out_pull_gets_public_data_only(make_organisation):
    make_organisation()

    response = APIClient().get(PULL_URL, {"cursor": "0"})

    assert response.status_code == 200
    body = response.json()
    assert "RW" in [country["code"] for country in body["changes"]["countries"]]
    assert set(body["changes"]) == {"countries"}
    assert body["access"] == {"organisation_ids": []}
    assert body["deleted"]["memberships"] == []


def raw_connection(autocommit):
    """A second real connection to the test database, outside the test's transaction."""
    raw = connection.get_new_connection(connection.get_connection_params())
    raw.autocommit = autocommit
    return raw


INSERT_ORGANISATION = (
    "INSERT INTO organisations_organisation (name, country_id, created_at, updated_at) "
    "VALUES (%s, 'RW', now(), now()) RETURNING id"
)


def remove_race_rows(cleanup):
    """Committed rows outlive the test's transaction, so remove them (and their tombstones)."""
    ids = [
        str(row[0])
        for row in cleanup.execute(
            "DELETE FROM organisations_organisation WHERE name LIKE 'race-%' RETURNING id"
        ).fetchall()
    ]
    if ids:
        cleanup.execute("DELETE FROM sync_synctombstone WHERE record_id = ANY(%s)", [ids])


@pytest.mark.django_db
def test_a_save_that_commits_late_is_not_skipped():
    """Transaction A starts first but commits after B: a pull taken in between must not
    move its cursor past A, otherwise A's row would never reach the phone."""
    slow, fast, cleanup = raw_connection(False), raw_connection(True), raw_connection(True)
    racers = Organisation.objects.filter(name__startswith="race-")
    try:
        slow_id = slow.execute(INSERT_ORGANISATION, ["race-slow"]).fetchone()[0]
        fast_id = fast.execute(INSERT_ORGANISATION, ["race-fast"]).fetchone()[0]

        rows, cursor = changed_rows(racers, 0, snapshot_bounds())
        assert rows == []  # fast is newer than slow, which is still running

        slow.commit()
        rows, _ = changed_rows(racers, cursor, snapshot_bounds())
        assert {row.id for row in rows} == {slow_id, fast_id}
    finally:
        slow.rollback()
        remove_race_rows(cleanup)
        for raw in (slow, fast, cleanup):
            raw.close()


@pytest.mark.django_db
def test_later_pulls_send_only_new_changes():
    writer, cleanup = raw_connection(True), raw_connection(True)
    racers = Organisation.objects.filter(name__startswith="race-")
    try:
        first_id = writer.execute(INSERT_ORGANISATION, ["race-first"]).fetchone()[0]
        rows, cursor = changed_rows(racers, 0, snapshot_bounds())
        assert [row.id for row in rows] == [first_id]

        second_id = writer.execute(INSERT_ORGANISATION, ["race-second"]).fetchone()[0]
        writer.execute(
            "UPDATE organisations_organisation SET name = 'race-first-renamed' WHERE id = %s",
            [first_id],
        )
        rows, _ = changed_rows(racers, cursor, snapshot_bounds())
        assert {row.id for row in rows} == {first_id, second_id}

        rows, cursor = changed_rows(racers, 0, snapshot_bounds())
        rows, _ = changed_rows(racers, cursor, snapshot_bounds())
        assert rows == []
    finally:
        remove_race_rows(cleanup)
        for raw in (writer, cleanup):
            raw.close()
