"""Query counts of list endpoints, measured with three rows: a query made once per row
shows up as a higher count, so a slow pattern fails here before it reaches users."""

import datetime

import pytest
from django.urls import reverse

from tenancies.models import DepositEntry, LeaseDocument
from tenancies.tests.conftest import rwf

ROWS = 3


@pytest.fixture
def three_leases(landlord, make_building, make_unit, make_tenant, make_lease):
    """Three leases, each with a deposit entry and a document."""
    building = make_building(landlord.organisation)
    leases = []
    for number in range(ROWS):
        tenant = make_tenant(landlord.organisation, full_name=f"Tenant {number}")
        lease = make_lease(make_unit(building, name=f"A{number}"), tenant)
        received = DepositEntry(
            organisation=landlord.organisation,
            lease=lease,
            kind=DepositEntry.Kind.RECEIVED,
            entry_date=datetime.date(2027, 1, 1),
        )
        received.amount = rwf(100_000)
        received.save()
        LeaseDocument.objects.create(
            organisation=landlord.organisation,
            lease=lease,
            kind=LeaseDocument.Kind.PDF,
            file="lease.pdf",
            size_bytes=1000,
        )
        leases.append(lease)
    return leases


@pytest.mark.django_db
@pytest.mark.parametrize(
    ("name", "queries"),
    # Leases also read the organisation's currency once, to check amounts.
    [("tenant", 2), ("lease", 3), ("deposit-entry", 2), ("lease-document", 2)],
)
def test_tenancy_lists(name, queries, landlord, three_leases, django_assert_num_queries):
    with django_assert_num_queries(queries):
        response = landlord.client.get(reverse(f"{name}-list"))

    assert len(response.json()["results"]) == ROWS


@pytest.mark.django_db
def test_my_leases(three_leases, make_user, client_for, django_assert_num_queries):
    renter = make_user(landlord=False)
    for lease in three_leases:
        # The same person renting three units from this landlord, under one record.
        lease.tenant = three_leases[0].tenant
        lease.save()
    three_leases[0].tenant.user = renter
    three_leases[0].tenant.save()

    # The leases with their places, then their documents, then their deposit entries.
    with django_assert_num_queries(3):
        response = client_for(renter).get(reverse("my-lease-list"))

    assert len(response.json()["results"]) == ROWS
