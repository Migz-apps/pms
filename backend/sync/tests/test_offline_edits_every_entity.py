"""Guards against offline edits being lost: every record type the phone can create and edit
offline keeps an edit made before the phone synced. A new record type that can be created
and edited offline must be added here."""

import uuid

import pytest

from sync.handlers import HANDLERS
from sync.tests.test_push import change, push
from tenancies.tests.conftest import money

# Per record type: the field edited offline, its value at creation and its edited value.
EDITS = {
    "organisations": ("name", "Offline flats", "Hillside flats"),
    "buildings": ("name", "Block A", "Block B"),
    "floors": ("name", "First floor", "Upper floor"),
    "units": ("name", "1A", "1B"),
    "tenants": ("full_name", "Aline", "Aline Uwase"),
    "leases": ("notice_days", 30, 10),
    "repair_requests": ("description", "Tap leaks", "Kitchen tap leaks"),
    "tasks": ("title", "Clean stairs", "Clean the stairs"),
}


def offline_entities():
    """Record types with fields that offline edits change by the newer-edit rule."""
    return {
        handler.entity
        for handler in HANDLERS.values()
        if handler.creatable and handler.editable - handler.server_wins
    }


def creations(member):
    """One record of each type, created offline in the order the phone would, by `member`
    (an account ID), who is given the task."""
    ids = {entity: str(uuid.uuid4()) for entity in EDITS}
    organisation = ids["organisations"]

    def create(entity, **values):
        field, created_value, _ = EDITS[entity]
        values = {field: created_value, **values}
        fields = {name: {"value": value} for name, value in values.items()}
        return change(
            entity,
            "create",
            ids[entity],
            fields=fields,
            minutes_ago=20,
            organisation=None if entity == "organisations" else organisation,
        )

    return ids, [
        create("organisations", country="RW"),
        create("buildings", address="KN 3 Rd"),
        create("floors", building=ids["buildings"], level=1),
        create("units", building=ids["buildings"], floor=ids["floors"], unit_type="apartment"),
        create("tenants"),
        create(
            "leases",
            unit=ids["units"],
            tenant=ids["tenants"],
            start_date="2027-01-01",
            rent=money(150_000),
            rent_period_months=1,
            due_day=5,
        ),
        create("repair_requests", building=ids["buildings"], unit=ids["units"], category="water"),
        create("tasks", building=ids["buildings"], assignee=member),
    ]


def test_every_record_type_edited_offline_is_covered():
    assert set(EDITS) == offline_entities()


@pytest.mark.django_db
def test_edits_made_before_the_first_sync_are_kept_for_every_record_type(make_user, client_for):
    user = make_user()
    ids, creates = creations(str(user.pk))
    edits = [
        change(
            entity,
            "update",
            ids[entity],
            fields={field: {"value": edited, "base": created}},
            minutes_ago=10,
        )
        for entity, (field, created, edited) in EDITS.items()
    ]

    results = push(client_for(user), *creates, *edits)

    created_results, edit_results = results[: len(creates)], results[len(creates) :]
    assert [result["status"] for result in created_results] == ["applied"] * len(creates), (
        created_results
    )
    for result in edit_results:
        field, _, edited = EDITS[result["entity"]]
        assert result["status"] == "applied", result
        assert result["refused_fields"] == [], result
        assert result["record"][field] == edited, result
