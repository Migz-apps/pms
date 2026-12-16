import uuid

import pytest

from ledger.balances import deposit_held
from ledger.models import LedgerTransaction
from organisations.models import Role
from sync.tests.test_push import change, push
from tenancies.models import DepositEntry
from tenancies.tests.conftest import money, rwf

DAY_MINUTES = 24 * 60


@pytest.fixture
def lease(unit, tenant, make_lease):
    return make_lease(unit, tenant)


def received(lease, minutes_ago=20, record_id=None):
    return change(
        "deposit_entries",
        "create",
        record_id or uuid.uuid4(),
        fields={
            "lease": {"value": str(lease.pk)},
            "kind": {"value": "received"},
            "amount": {"value": money(300_000)},
            "entry_date": {"value": "2027-01-01"},
        },
        organisation=lease.organisation.pk,
        minutes_ago=minutes_ago,
    )


def reversal(lease, reverses, minutes_ago=10):
    return change(
        "deposit_entries",
        "create",
        uuid.uuid4(),
        fields={
            "lease": {"value": str(lease.pk)},
            "kind": {"value": "reversal"},
            "amount": {"value": money(300_000)},
            "entry_date": {"value": "2027-01-01"},
            "reason": {"value": "Typed twice"},
            "reverses": {"value": str(reverses)},
        },
        organisation=lease.organisation.pk,
        minutes_ago=minutes_ago,
    )


@pytest.mark.django_db
def test_an_entry_sent_again_under_a_new_change_id_is_recorded_once(landlord, lease):
    """As when a phone resends after the change IDs have expired (50 days)."""
    create = received(lease)
    (first,) = push(landlord.client, create)

    (again,) = push(landlord.client, {**create, "id": str(uuid.uuid4())})

    assert (first["status"], again["status"]) == ("applied", "applied")
    assert again["record_id"] == first["record_id"]
    assert DepositEntry.objects.count() == 1
    assert LedgerTransaction.objects.count() == 1
    assert DepositEntry.objects.get().client_id == create["record_id"]


@pytest.mark.django_db
def test_an_entry_not_sent_yet_can_be_reversed_offline(landlord, lease):
    create = received(lease)

    created, reversed_entry = push(
        landlord.client, create, reversal(lease, reverses=create["record_id"])
    )

    assert reversed_entry["status"] == "applied", reversed_entry
    assert reversed_entry["record"]["reverses"] == created["record_id"]
    assert deposit_held(lease) == rwf(0)


@pytest.mark.django_db
@pytest.mark.parametrize(
    ("reversal_minutes_ago", "status"),
    [(9 * DAY_MINUTES, "applied"), (1, "rejected")],
)
def test_the_seven_days_count_on_the_phone_not_on_arrival(
    reversal_minutes_ago, status, landlord, lease
):
    """Made 10 days ago and sent today: reversed the next day on the phone is in time,
    reversed today is too late."""
    create = received(lease, minutes_ago=10 * DAY_MINUTES)

    _, result = push(
        landlord.client,
        create,
        reversal(lease, reverses=create["record_id"], minutes_ago=reversal_minutes_ago),
    )

    assert result["status"] == status, result
    if status == "rejected":
        assert result["error"]["errors"][0]["code"] == "reversal_window_passed"


@pytest.mark.django_db
def test_managers_cannot_reverse_offline(landlord, lease, add_member, client_for):
    manager = add_member(landlord.organisation, Role.MANAGER).user
    client = client_for(manager)
    create = received(lease)

    _, result = push(client, create, reversal(lease, reverses=create["record_id"]))

    assert result["status"] == "rejected"
    assert result["error"]["code"] == "role_not_allowed"


@pytest.mark.django_db
def test_phones_learn_when_an_entry_was_made(landlord, lease):
    """The time it was made on the phone, from which the 7 days for a reversal count."""
    (created,) = push(landlord.client, received(lease, minutes_ago=3 * DAY_MINUTES))

    made_at = created["record"]["made_at"]
    entry = DepositEntry.objects.get(pk=created["record_id"])
    assert made_at == min(entry.field_changed_at.values())
    assert made_at < int(entry.created_at.timestamp() * 1000) - 2 * DAY_MINUTES * 60_000
