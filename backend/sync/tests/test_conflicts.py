from datetime import UTC, datetime
from types import SimpleNamespace

from organisations.models import Organisation
from sync.conflicts import edit_time_ms, split_fields, to_ms

NOW = 1_800_000_000_000
CREATED = datetime(2026, 1, 1, tzinfo=UTC)


def organisation(field_changed_at=None):
    return SimpleNamespace(
        _meta=Organisation._meta,
        created_at=CREATED,
        field_changed_at=field_changed_at or {},
    )


def test_edit_time_uses_only_the_elapsed_time_on_the_phone():
    # The phone's clock is 3 years behind, but the edit was made 10 minutes before sending.
    phone_sent_at = 1_700_000_000_000
    phone_edited_at = phone_sent_at - 600_000

    assert edit_time_ms(NOW, phone_sent_at, phone_edited_at) == NOW - 600_000


def test_timing_that_does_not_add_up_is_doubtful():
    assert edit_time_ms(NOW, sent_at=1_000, edited_at=2_000) is None


def test_newer_offline_edit_wins():
    record = organisation({"name": NOW - 3_600_000})

    accepted, refused = split_fields(
        record, {"name": "Online"}, {"name": {"value": "Offline"}}, NOW - 60_000, frozenset()
    )

    assert accepted == {"name": "Offline"}
    assert refused == []


def test_older_offline_edit_loses():
    record = organisation({"name": NOW - 60_000})

    accepted, refused = split_fields(
        record, {"name": "Online"}, {"name": {"value": "Offline"}}, NOW - 3_600_000, frozenset()
    )

    assert accepted == {}
    assert refused == ["name"]


def test_untouched_field_counts_as_changed_when_the_record_was_created():
    record = organisation()

    accepted, _ = split_fields(
        record, {"name": "X"}, {"name": {"value": "Y"}}, to_ms(CREATED) + 1, frozenset()
    )

    assert accepted == {"name": "Y"}


def test_server_wins_fields_need_the_value_the_phone_started_from():
    record = organisation()
    current = {"name": "Current"}

    kept, refused = split_fields(
        record, current, {"name": {"value": "New", "base": "Stale"}}, NOW, frozenset({"name"})
    )
    applied, _ = split_fields(
        record, current, {"name": {"value": "New", "base": "Current"}}, NOW, frozenset({"name"})
    )

    assert (kept, refused) == ({}, ["name"])
    assert applied == {"name": "New"}


def test_doubtful_timing_falls_back_to_the_server_wins_rule():
    record = organisation()
    current = {"name": "Current"}

    _, refused = split_fields(
        record, current, {"name": {"value": "New", "base": "Stale"}}, None, frozenset()
    )
    applied, _ = split_fields(
        record, current, {"name": {"value": "New", "base": "Current"}}, None, frozenset()
    )

    assert refused == ["name"]
    assert applied == {"name": "New"}
