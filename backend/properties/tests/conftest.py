from types import SimpleNamespace

import pytest

from organisations.models import Role
from organisations.tests import conftest as organisation_fixtures
from properties.models import Building, Floor, Unit

# The organisation fixtures, shared with these tests.
make_user = organisation_fixtures.make_user
make_organisation = organisation_fixtures.make_organisation
add_member = organisation_fixtures.add_member
client_for = organisation_fixtures.client_for


@pytest.fixture
def landlord(make_organisation, client_for):
    """An organisation with its owner, and an API client working in it as the owner."""
    organisation, owner = make_organisation()
    return SimpleNamespace(
        organisation=organisation, owner=owner, client=client_for(owner, organisation)
    )


@pytest.fixture
def staff_client(landlord, add_member, client_for):
    """A staff member's client; `.membership` to assign them buildings."""
    membership = add_member(landlord.organisation, Role.STAFF)
    client = client_for(membership.user, landlord.organisation)
    client.membership = membership
    return client


@pytest.fixture
def make_building():
    def make(organisation, name="Kigali Heights", **fields):
        fields.setdefault("address", "KG 7 Ave, Kacyiru")
        return Building.objects.create(organisation=organisation, name=name, **fields)

    return make


@pytest.fixture
def make_unit():
    def make(building, name="A1", unit_type="apartment", **fields):
        return Unit.objects.create(
            organisation=building.organisation,
            building=building,
            name=name,
            unit_type=unit_type,
            **fields,
        )

    return make


@pytest.fixture
def make_floor():
    def make(building, level=0, name="Ground floor"):
        return Floor.objects.create(
            organisation=building.organisation, building=building, name=name, level=level
        )

    return make
