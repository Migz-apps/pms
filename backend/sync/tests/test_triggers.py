import time

import pytest
from django.apps import apps
from django.db import connection

from countries.models import Country
from organisations.models import Membership, Role
from sync.conflicts import edit_time
from sync.models import SyncTombstone, SyncTrackedModel


def now_ms():
    return int(time.time() * 1000)


@pytest.mark.django_db
def test_every_tracked_table_has_the_sync_triggers():
    """Guards against a new offline model whose changes would never reach phones."""
    tables = [
        model._meta.db_table for model in apps.get_models() if issubclass(model, SyncTrackedModel)
    ]
    with connection.cursor() as cursor:
        cursor.execute(
            "SELECT tgrelid::regclass::text, tgname FROM pg_trigger WHERE tgname LIKE 'sync_%%'"
        )
        installed = set(cursor.fetchall())

    assert {"countries_country", "organisations_organisation", "organisations_membership"} <= set(
        tables
    )
    for table in tables:
        assert (table, "sync_track_change") in installed, table
        assert (table, "sync_record_deletion") in installed, table


@pytest.mark.django_db
def test_existing_rows_were_stamped():
    assert Country.objects.get(code="RW").sync_version is not None


@pytest.mark.django_db
def test_every_write_records_its_transaction(make_organisation):
    organisation, _ = make_organisation()
    with connection.cursor() as cursor:
        cursor.execute("SELECT pg_current_xact_id()::text::bigint")
        transaction_id = cursor.fetchone()[0]

    organisation.refresh_from_db()

    assert organisation.sync_version == transaction_id
    assert organisation.field_changed_at == {}


@pytest.mark.django_db
def test_only_changed_fields_get_a_change_time(make_organisation):
    organisation, _ = make_organisation()
    before = now_ms()

    organisation.name = "Renamed"
    organisation.save()

    organisation.refresh_from_db()
    assert set(organisation.field_changed_at) == {"name"}
    assert before - 1000 <= organisation.field_changed_at["name"] <= now_ms() + 1000


@pytest.mark.django_db
def test_offline_edit_time_is_used_when_sync_applies_a_change(make_organisation):
    organisation, _ = make_organisation()
    an_hour_ago = now_ms() - 3_600_000

    with edit_time(an_hour_ago):
        organisation.name = "Edited offline"
        organisation.save()
    organisation.name = "Edited online"
    organisation.save(update_fields=["name"])

    organisation.refresh_from_db()
    assert organisation.field_changed_at["name"] > an_hour_ago


@pytest.mark.django_db
def test_change_times_cannot_be_written_by_code(make_organisation):
    organisation, _ = make_organisation()

    organisation.field_changed_at = {"name": 1}
    organisation.save()

    organisation.refresh_from_db()
    assert organisation.field_changed_at == {}


@pytest.mark.django_db
def test_deletions_leave_a_tombstone(make_organisation, add_member):
    organisation, _ = make_organisation()
    staff = add_member(organisation, Role.STAFF)
    staff_id = staff.pk

    staff.delete()

    tombstone = SyncTombstone.objects.get(record_id=str(staff_id))
    assert tombstone.entity == "memberships"
    assert tombstone.organisation_id == organisation.id
    assert tombstone.sync_version is not None


@pytest.mark.django_db
def test_deleting_an_organisation_leaves_tombstones_for_everything_in_it(make_organisation):
    organisation, _ = make_organisation()
    organisation_id = str(organisation.id)
    membership_ids = {str(pk) for pk in Membership.objects.values_list("pk", flat=True)}

    organisation.delete()

    entities = dict(SyncTombstone.objects.values_list("record_id", "entity"))
    assert entities[organisation_id] == "organisations"
    assert {pk for pk, entity in entities.items() if entity == "memberships"} == membership_ids
