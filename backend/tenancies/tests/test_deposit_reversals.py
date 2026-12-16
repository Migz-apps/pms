from decimal import Decimal

import pytest
from django.urls import reverse
from django.utils import timezone

from audit.models import AuditEvent
from ledger.balances import deposit_held
from ledger.models import LedgerTransaction
from organisations.models import Role
from sync.models import ChangeEvent
from tenancies import deposits
from tenancies.models import DepositEntry
from tenancies.tests.conftest import money, rwf

LIST = reverse("deposit-entry-list")
DAY_MS = 24 * 60 * 60 * 1000


@pytest.fixture
def lease(unit, tenant, make_lease):
    return make_lease(unit, tenant)


def entry(lease, kind, amount, **fields):
    return {
        "lease": str(lease.pk),
        "kind": kind,
        "amount": money(amount),
        "entry_date": "2027-01-01",
        **fields,
    }


def record(client, body):
    return client.post(LIST, body, format="json")


def reversal_of(created, lease, reason="Typed twice"):
    amount = int(Decimal(created["amount"]["amount"]))
    return entry(lease, "reversal", amount, reverses=created["id"], reason=reason)


def error_code(response):
    return response.json()["errors"][0]["code"]


@pytest.mark.django_db
def test_every_entry_is_posted_and_audited_as_a_money_event(landlord, lease):
    created = record(landlord.client, entry(lease, "received", 300_000)).json()

    posted = LedgerTransaction.objects.get(source_id=created["id"])
    assert posted.kind == "deposit_received"
    assert deposit_held(lease) == rwf(300_000)
    event = AuditEvent.objects.get(action="deposit.recorded")
    assert (event.amount, event.payment_status) == (rwf(300_000), "recorded")
    assert event.changes["ledger_transaction"] == [None, str(posted.pk)]


@pytest.mark.django_db
def test_an_owner_reverses_an_entry_with_its_exact_opposite(landlord, lease, tenant, make_user):
    tenant.user = make_user(landlord=False)
    tenant.save()
    created = record(landlord.client, entry(lease, "received", 300_000)).json()

    response = record(landlord.client, reversal_of(created, lease))

    assert response.status_code == 201, response.json()
    reversal = DepositEntry.objects.get(kind="reversal")
    # Dated the day it is made, whatever date the phone sent.
    assert reversal.entry_date == timezone.localdate()
    assert str(reversal.reverses_id) == created["id"]
    original = LedgerTransaction.objects.get(source_id=created["id"])
    assert LedgerTransaction.objects.get(source_id=str(reversal.pk)).reverses == original
    assert deposit_held(lease) == rwf(0)
    # Both entries stay.
    assert DepositEntry.objects.count() == 2
    event = AuditEvent.objects.get(action="deposit.reversed")
    assert (event.amount, event.payment_status) == (rwf(300_000), "reversed")
    told = ChangeEvent.objects.get(record_id=str(reversal.pk)).recipients.all()
    assert tenant.user in told


@pytest.mark.django_db
def test_managers_record_but_cannot_reverse(landlord, lease, add_member, client_for):
    manager = add_member(landlord.organisation, Role.MANAGER).user
    client = client_for(manager, landlord.organisation)
    created = record(client, entry(lease, "received", 300_000))

    response = record(client, reversal_of(created.json(), lease))

    assert created.status_code == 201
    assert response.status_code == 403
    assert response.json()["code"] == "role_not_allowed"


@pytest.mark.django_db
def test_after_seven_days_only_the_platform_team_reverses(landlord, lease, monkeypatch):
    created = record(landlord.client, entry(lease, "received", 300_000)).json()
    eight_days_later = deposits._now_ms() + 8 * DAY_MS
    monkeypatch.setattr(deposits, "_now_ms", lambda: eight_days_later)

    response = record(landlord.client, reversal_of(created, lease))

    assert response.status_code == 400
    assert error_code(response) == "reversal_window_passed"


@pytest.mark.django_db
@pytest.mark.parametrize(
    ("change", "code"),
    [
        ({"reason": ""}, "reason_required"),
        ({"amount": money(1)}, "reversal_amount"),
        ({"reverses": None}, "required"),
        ({"kind": "refund", "reason": ""}, "invalid"),
    ],
)
def test_a_reversal_is_whole_named_and_explained(change, code, landlord, lease):
    created = record(landlord.client, entry(lease, "received", 300_000)).json()

    response = record(landlord.client, {**reversal_of(created, lease), **change})

    assert response.status_code == 400
    assert error_code(response) == code


@pytest.mark.django_db
def test_an_entry_of_another_lease_cannot_be_named(
    landlord, lease, make_unit, make_tenant, make_lease
):
    other = make_lease(
        make_unit(lease.unit.building, name="B9"), make_tenant(landlord.organisation)
    )
    created = record(landlord.client, entry(other, "received", 300_000)).json()

    response = record(landlord.client, reversal_of(created, lease))

    assert response.status_code == 400
    assert error_code(response) == "invalid"


@pytest.mark.django_db
def test_once_only_and_never_a_reversal(landlord, lease):
    created = record(landlord.client, entry(lease, "received", 300_000)).json()
    reversal = record(landlord.client, reversal_of(created, lease)).json()

    twice = record(landlord.client, reversal_of(created, lease))
    of_reversal = record(landlord.client, reversal_of(reversal, lease))

    assert error_code(twice) == "already_reversed"
    assert error_code(of_reversal) == "not_reversible"


@pytest.mark.django_db
def test_undoing_a_receipt_never_leaves_less_than_nothing(landlord, lease):
    received = record(landlord.client, entry(lease, "received", 300_000)).json()
    record(landlord.client, entry(lease, "refund", 300_000))

    response = record(landlord.client, reversal_of(received, lease))

    assert response.status_code == 400
    assert error_code(response) == "more_than_held"
