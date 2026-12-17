"""Late fees as each lease sets them: once per late charge, after the grace days."""

import datetime
from decimal import Decimal

import pytest

from billing import late_fees
from billing.models import Invoice
from billing.tests.conftest import DAY, make_payment, rwf

GRACE = 3


def day_after_grace(days=1):
    return DAY + datetime.timedelta(days=GRACE + days)


def with_fee(lease, **terms):
    for name, value in terms.items():
        setattr(lease, name, value)
    lease.late_fee_grace_days = GRACE
    lease.save()
    return lease


@pytest.mark.django_db
def test_a_fixed_fee_is_added_once_after_the_grace_days(billed_lease):
    with_fee(billed_lease, late_fee_kind="fixed", late_fee_amount=rwf(5_000))

    assert late_fees.apply(billed_lease, day_after_grace(0)) == []
    (fee,) = late_fees.apply(billed_lease, day_after_grace())

    assert (fee.kind, fee.amount) == ("late_fee", rwf(5_000))
    assert fee.late_fee_for == Invoice.objects.get(kind="rent")
    assert fee.due_date == day_after_grace()
    assert late_fees.apply(billed_lease, day_after_grace(2)) == []


@pytest.mark.django_db
def test_a_percentage_is_of_what_is_still_unpaid(billed_lease):
    with_fee(billed_lease, late_fee_kind="percent", late_fee_percent=Decimal("10.00"))
    make_payment(billed_lease, amount=100_000)

    (fee,) = late_fees.apply(billed_lease, day_after_grace())

    assert fee.amount == rwf(5_000)


@pytest.mark.django_db
def test_a_percentage_fee_is_rounded_up_to_a_whole_franc(billed_lease):
    with_fee(billed_lease, late_fee_kind="percent", late_fee_percent=Decimal("1.50"))
    make_payment(billed_lease, amount=100_001)

    (fee,) = late_fees.apply(billed_lease, day_after_grace())

    assert fee.amount == rwf(750)  # 1.5 % of 49,999 is 749.985


@pytest.mark.django_db
def test_nothing_is_added_when_the_charge_is_paid_or_the_lease_has_no_fee(billed_lease):
    assert late_fees.apply(billed_lease, day_after_grace(10)) == []

    with_fee(billed_lease, late_fee_kind="fixed", late_fee_amount=rwf(5_000))
    make_payment(billed_lease, amount=150_000)

    assert late_fees.apply(billed_lease, day_after_grace(10)) == []
