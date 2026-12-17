import datetime

import pytest

from billing import dates, issuing
from billing.models import Invoice, Payment
from core.money import Money
from ledger.tests import conftest as ledger_fixtures

# The organisation, property, tenancy and ledger fixtures, shared with these tests.
make_user = ledger_fixtures.make_user
make_organisation = ledger_fixtures.make_organisation
add_member = ledger_fixtures.add_member
client_for = ledger_fixtures.client_for
landlord = ledger_fixtures.landlord
staff_client = ledger_fixtures.staff_client
make_building = ledger_fixtures.make_building
make_unit = ledger_fixtures.make_unit
make_floor = ledger_fixtures.make_floor
make_tenant = ledger_fixtures.make_tenant
make_lease = ledger_fixtures.make_lease
unit = ledger_fixtures.unit
tenant = ledger_fixtures.tenant
lease = ledger_fixtures.lease
check_as_at_commit = ledger_fixtures.check_as_at_commit

DAY = datetime.date(2027, 1, 5)
# The day billing tests run on, whatever the real date: the day after DAY.
TODAY = datetime.date(2027, 1, 6)


@pytest.fixture(autouse=True)
def billing_day(monkeypatch):
    monkeypatch.setattr(dates, "made_day", lambda: TODAY)
    monkeypatch.setattr(dates, "today", lambda: TODAY)


def rwf(amount):
    return Money.parse(str(amount), "RWF")


def money(amount):
    """A Money value as the API sends and receives it."""
    return {"amount": f"{amount}.00", "currency": "RWF"}


def make_invoice(lease, number="INV-2027-000001", kind="rent", amount=150_000, **fields):
    """An invoice row as is, without posting it (for the database rule tests)."""
    if kind in ("rent", "credit"):
        fields.setdefault("period_start", DAY)
        fields.setdefault("period_end", DAY + datetime.timedelta(days=30))
    invoice = Invoice(
        organisation=lease.organisation,
        lease=lease,
        kind=kind,
        number=number,
        issue_date=DAY,
        due_date=DAY,
        **fields,
    )
    invoice.amount = rwf(amount)
    invoice.save()
    return invoice


def make_payment(lease, amount=150_000, **fields):
    """A payment row as is, without posting it (for the database rule tests)."""
    payment = Payment(
        organisation=lease.organisation, lease=lease, paid_on=DAY, method="cash", **fields
    )
    payment.amount = rwf(amount)
    payment.save()
    return payment


def bill(lease, today):
    """Issues what is due on `today` for `lease`, as run_billing does."""
    return issuing.bill_lease(lease.pk, today)


@pytest.fixture
def billed_lease(unit, tenant, make_lease):
    """A monthly lease (RWF 150,000 due on the 5th) billed from 5 January 2027, with its
    January rent issued."""
    lease = make_lease(unit, tenant, start_date=DAY, billing_starts_on=DAY)
    bill(lease, DAY)
    return lease
