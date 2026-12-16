import datetime

import pytest
from django.db import connection

from core.money import Money
from ledger import chart
from ledger.posting import Line, post
from tenancies.models import DepositEntry
from tenancies.tests import conftest as tenancy_fixtures

# The organisation, property and tenancy fixtures, shared with these tests.
make_user = tenancy_fixtures.make_user
make_organisation = tenancy_fixtures.make_organisation
add_member = tenancy_fixtures.add_member
client_for = tenancy_fixtures.client_for
landlord = tenancy_fixtures.landlord
staff_client = tenancy_fixtures.staff_client
make_building = tenancy_fixtures.make_building
make_unit = tenancy_fixtures.make_unit
make_floor = tenancy_fixtures.make_floor
make_tenant = tenancy_fixtures.make_tenant
make_lease = tenancy_fixtures.make_lease
unit = tenancy_fixtures.unit
tenant = tenancy_fixtures.tenant

DAY = datetime.date(2027, 1, 5)


def rwf(amount):
    return Money.parse(str(amount), "RWF")


def check_as_at_commit():
    """Run the checks the database keeps for the commit (tests never commit)."""
    with connection.cursor() as cursor:
        cursor.execute("SET CONSTRAINTS ALL IMMEDIATE")


@pytest.fixture
def lease(unit, tenant, make_lease):
    return make_lease(unit, tenant)


def post_deposit(lease, amount=300_000, kind="received"):
    """Records a deposit entry for `lease` and posts it; returns the ledger transaction."""
    entry = DepositEntry.objects.create(
        organisation=lease.organisation,
        lease=lease,
        kind=kind,
        amount_hundredths=amount * 100,
        amount_currency="RWF",
        entry_date=DAY,
        reason="" if kind != "deduction" else "Broken window",
    )
    ledger_kind, debit, credit = chart.DEPOSIT_POSTINGS[kind]
    return post(
        organisation=lease.organisation,
        occurred_on=DAY,
        kind=ledger_kind,
        source=entry,
        lines=[Line(debit, rwf(amount), lease), Line(credit, -rwf(amount), lease)],
    )


@pytest.fixture
def deposit(lease):
    """Posts a deposit movement for `lease`; returns its ledger transaction."""

    def make(amount=300_000, kind="received"):
        return post_deposit(lease, amount, kind)

    return make
