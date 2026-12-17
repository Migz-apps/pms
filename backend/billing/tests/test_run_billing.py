"""The daily command: rent now due, credits and late fees, and nothing twice."""

import datetime
import io

import pytest
from django.core.management import call_command

from billing import dates
from billing.models import Invoice
from billing.tests.conftest import DAY, rwf


def run():
    output = io.StringIO()
    call_command("run_billing", stdout=output)
    return output.getvalue()


@pytest.mark.django_db
def test_the_daily_command_bills_every_lease_once(unit, tenant, make_lease, monkeypatch):
    lease = make_lease(
        unit,
        tenant,
        start_date=DAY,
        billing_starts_on=DAY,
        late_fee_kind="fixed",
        late_fee_amount=rwf(5_000),
        late_fee_grace_days=3,
    )
    monkeypatch.setattr(dates, "today", lambda: datetime.date(2027, 1, 10))

    first = run()
    again = run()

    assert first == "Issued 1 rent invoices and credits, and 1 late fees.\n"
    assert again == "Issued 0 rent invoices and credits, and 0 late fees.\n"
    assert list(lease.invoices.values_list("kind", flat=True)) == ["rent", "late_fee"]
    assert Invoice.objects.count() == 2
