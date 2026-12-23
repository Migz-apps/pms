import uuid

import pytest
from django.urls import reverse

from organisations.tests.conftest import assign_buildings
from sync.tests.test_push import change, push
from tenancies.models import DepositEntry, Lease, Tenant
from tenancies.tests.conftest import money

PULL_URL = reverse("sync-pull")


def pull(client, cursor="0"):
    return client.get(PULL_URL, {"cursor": cursor}).json()


@pytest.mark.django_db
def test_a_tenant_and_their_lease_created_offline_together(landlord, unit):
    tenant_id = uuid.uuid4()
    organisation = landlord.organisation.pk

    tenant, lease = push(
        landlord.client,
        change(
            "tenants",
            "create",
            tenant_id,
            fields={"full_name": {"value": "Aline"}, "phone": {"value": "0788123456"}},
            organisation=organisation,
        ),
        change(
            "leases",
            "create",
            uuid.uuid4(),
            fields={
                "unit": {"value": str(unit.pk)},
                # Named by the tenant's temporary ID, swapped for the real one.
                "tenant": {"value": str(tenant_id)},
                "start_date": {"value": "2027-01-01"},
                "rent": {"value": money(150_000)},
                "rent_period_months": {"value": 1},
                "due_day": {"value": 5},
            },
            organisation=organisation,
        ),
    )

    assert (tenant["status"], lease["status"]) == ("applied", "applied"), (tenant, lease)
    created = Tenant.objects.get()
    assert created.phone == "+250788123456"
    assert Lease.objects.get().tenant == created


@pytest.mark.django_db
def test_staff_phones_get_tenants_in_part_and_no_money(
    landlord, staff_client, tenant, unit, make_lease
):
    lease = make_lease(unit, tenant)
    assign_buildings(staff_client.membership, unit.building)
    DepositEntry.objects.create(
        organisation=landlord.organisation,
        lease=lease,
        kind="received",
        amount_hundredths=10_000_000,
        amount_currency="RWF",
        entry_date="2027-01-01",
    )

    staff = pull(staff_client)["changes"]
    owner = pull(landlord.client)["changes"]

    (row,) = staff["tenants"]
    assert set(row) == {"id", "organisation", "full_name", "phone", "current_unit", "archived"}
    assert row["current_unit"] == str(unit.pk)
    assert (staff["leases"], staff["deposit_entries"], staff["lease_documents"]) == ([], [], [])
    assert len(owner["leases"]) == 1
    assert len(owner["deposit_entries"]) == 1
    assert "notes" in owner["tenants"][0]


@pytest.mark.django_db
def test_a_new_lease_reaches_staff_through_the_tenant(landlord, staff_client, tenant, unit):
    assign_buildings(staff_client.membership, unit.building)
    cursor = pull(staff_client)["cursor"]

    landlord.client.post(
        reverse("lease-list"),
        {
            "unit": str(unit.pk),
            "tenant": str(tenant.pk),
            "start_date": "2027-01-01",
            "rent": money(150_000),
            "rent_period_months": 1,
            "due_day": 5,
        },
        format="json",
    )

    (row,) = pull(staff_client, cursor)["changes"]["tenants"]
    assert row["current_unit"] == str(unit.pk)


@pytest.mark.django_db
def test_deposit_entries_are_created_offline_but_never_changed(landlord, unit, tenant, make_lease):
    lease = make_lease(unit, tenant)
    entry_id = uuid.uuid4()

    (created,) = push(
        landlord.client,
        change(
            "deposit_entries",
            "create",
            entry_id,
            fields={
                "lease": {"value": str(lease.pk)},
                "kind": {"value": "received"},
                "amount": {"value": money(300_000)},
                "entry_date": {"value": "2027-01-01"},
            },
            organisation=landlord.organisation.pk,
        ),
    )
    (changed,) = push(
        landlord.client,
        change(
            "deposit_entries",
            "update",
            created["record_id"],
            fields={"kind": {"value": "refund", "base": "received"}},
        ),
    )

    assert created["status"] == "applied", created
    assert DepositEntry.objects.get().recorded_by == landlord.owner
    assert changed["status"] == "rejected"
    assert changed["error"]["errors"][0]["code"] == "field_not_syncable"


@pytest.mark.django_db
def test_offline_rent_changes_apply_only_to_the_rent_the_phone_saw(
    landlord, unit, tenant, make_lease
):
    lease = make_lease(unit, tenant)

    (stale,) = push(
        landlord.client,
        change(
            "leases",
            "update",
            lease.pk,
            fields={"rent": {"value": money(170_000), "base": money(140_000)}},
            minutes_ago=0,
        ),
    )

    assert stale["status"] == "conflict"
    lease.refresh_from_db()
    assert str(lease.rent) == "RWF 150,000"
