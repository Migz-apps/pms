import importlib

import pytest
from django.apps import apps

from ledger.balances import deposit_held
from ledger.models import LedgerTransaction
from tenancies.models import DepositEntry
from tenancies.tests.conftest import START, rwf

migration = importlib.import_module("tenancies.migrations.0005_deposits_into_the_ledger")


def recorded_before_the_ledger(lease, kind, amount, reason=""):
    """An entry saved as step 6 saved them: not posted to the ledger."""
    entry = DepositEntry(
        organisation=lease.organisation, lease=lease, kind=kind, entry_date=START, reason=reason
    )
    entry.amount = rwf(amount)
    entry.save()
    return entry


@pytest.mark.django_db
def test_entries_made_before_the_ledger_are_posted_once(unit, tenant, make_lease):
    lease = make_lease(unit, tenant)
    received = recorded_before_the_ledger(lease, "received", 300_000)
    recorded_before_the_ledger(lease, "deduction", 50_000, reason="Broken window")
    recorded_before_the_ledger(lease, "refund", 100_000)

    migration.deposits_into_the_ledger(apps, None)
    migration.deposits_into_the_ledger(apps, None)  # Runs safely twice.

    assert LedgerTransaction.objects.count() == 3
    posted = LedgerTransaction.objects.get(source_id=str(received.pk))
    assert (posted.occurred_on, posted.kind) == (START, "deposit_received")
    assert deposit_held(lease) == rwf(150_000)
