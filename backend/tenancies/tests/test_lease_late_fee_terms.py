"""A lease's late fee is either absent or complete, whatever the application code does."""

from decimal import Decimal

import pytest
from django.db import IntegrityError, transaction

from tenancies.tests.conftest import rwf


@pytest.mark.django_db
@pytest.mark.parametrize(
    "fields",
    [
        {},
        {"late_fee_kind": "fixed", "late_fee_amount": rwf(5_000), "late_fee_grace_days": 3},
        {"late_fee_kind": "percent", "late_fee_percent": Decimal("5.00"), "late_fee_grace_days": 0},
    ],
)
def test_no_late_fee_or_a_complete_one_is_accepted(unit, tenant, make_lease, fields):
    make_lease(unit, tenant, **fields)


@pytest.mark.django_db
@pytest.mark.parametrize(
    "fields",
    [
        {"late_fee_kind": "fixed", "late_fee_grace_days": 3},
        {"late_fee_kind": "fixed", "late_fee_amount": rwf(5_000)},
        {"late_fee_kind": "percent", "late_fee_percent": Decimal("120"), "late_fee_grace_days": 3},
        {"late_fee_kind": "percent", "late_fee_amount": rwf(5_000), "late_fee_grace_days": 3},
        {"late_fee_grace_days": 3},
    ],
)
def test_an_incomplete_late_fee_is_refused(unit, tenant, make_lease, fields):
    with pytest.raises(IntegrityError, match="lease_late_fee_complete"), transaction.atomic():
        make_lease(unit, tenant, **fields)
