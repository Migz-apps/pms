import pytest
from django.urls import reverse


@pytest.fixture
def renting(landlord, tenant, unit, make_lease, make_user, client_for):
    tenant.user = make_user(landlord=False)
    tenant.save()
    return make_lease(unit, tenant), client_for(tenant.user)


@pytest.mark.django_db
def test_a_tenant_lease_names_its_organisation_by_id(renting):
    """The app shows each landlord's leases in that landlord's tenant portal only."""
    lease, client = renting

    (shown,) = client.get(reverse("my-lease-list")).json()["results"]

    assert shown["organisation"] == str(lease.organisation_id)
