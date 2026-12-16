import uuid

import pytest

from sync.tests.test_push import change, push
from tenancies.models import Lease
from tenancies.tests.conftest import money


@pytest.mark.django_db
def test_a_lease_created_offline_keeps_the_edits_made_before_sync(landlord, unit, tenant):
    """Seen on a phone: notice went back to 30 days while the deposit correction was kept."""
    create = change(
        "leases",
        "create",
        uuid.uuid4(),
        fields={
            "unit": {"value": str(unit.pk)},
            "tenant": {"value": str(tenant.pk)},
            "start_date": {"value": "2027-01-01"},
            "rent": {"value": money(150_000)},
            "rent_period_months": {"value": 1},
            "due_day": {"value": 5},
            "deposit": {"value": money(300_000)},
            "notice_days": {"value": 30},
        },
        organisation=landlord.organisation.pk,
        minutes_ago=15,
    )
    edit = change(
        "leases",
        "update",
        create["record_id"],
        fields={
            "notice_days": {"value": 10, "base": 30},
            "deposit": {"value": money(250_000), "base": money(300_000)},
        },
        minutes_ago=5,
    )

    created, edited = push(landlord.client, create, edit)

    assert created["status"] == "applied", created
    assert edited["status"] == "applied", edited
    assert edited["refused_fields"] == []
    lease = Lease.objects.get()
    assert lease.notice_days == 10
    assert str(lease.deposit) == "RWF 250,000"
