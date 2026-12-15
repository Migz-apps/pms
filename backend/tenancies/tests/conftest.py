import datetime

import pytest

from core.money import Money
from properties.tests import conftest as property_fixtures
from tenancies.models import Lease, Tenant

# The organisation and property fixtures, shared with these tests.
make_user = property_fixtures.make_user
make_organisation = property_fixtures.make_organisation
add_member = property_fixtures.add_member
client_for = property_fixtures.client_for
landlord = property_fixtures.landlord
staff_client = property_fixtures.staff_client
make_building = property_fixtures.make_building
make_unit = property_fixtures.make_unit
make_floor = property_fixtures.make_floor

START = datetime.date(2027, 1, 1)


def rwf(amount):
    return Money.parse(str(amount), "RWF")


@pytest.fixture
def make_tenant():
    def make(organisation, full_name="Aline Uwase", **fields):
        return Tenant.objects.create(organisation=organisation, full_name=full_name, **fields)

    return make


@pytest.fixture
def make_lease():
    def make(unit, tenant, **fields):
        fields.setdefault("start_date", START)
        fields.setdefault("rent", rwf(150_000))
        fields.setdefault("rent_period_months", 1)
        fields.setdefault("due_day", 5)
        lease = Lease(organisation=unit.organisation, unit=unit, tenant=tenant)
        for name, value in fields.items():
            setattr(lease, name, value)
        lease.save()
        return lease

    return make


@pytest.fixture
def unit(landlord, make_building, make_unit):
    return make_unit(make_building(landlord.organisation))


@pytest.fixture
def tenant(landlord, make_tenant):
    return make_tenant(landlord.organisation)


def money(amount):
    """A Money value as the API sends and receives it."""
    return {"amount": f"{amount}.00", "currency": "RWF"}
