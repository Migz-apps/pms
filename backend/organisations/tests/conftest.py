import itertools

import pytest
from rest_framework.test import APIClient

from accounts.models import User
from countries.models import Country
from organisations.models import (
    BuildingAssignment,
    LandlordApplication,
    Membership,
    Organisation,
    Role,
)


@pytest.fixture
def make_user(db):
    numbers = itertools.count(100_000)

    def make(landlord=True, **fields):
        """An account; an approved landlord unless `landlord=False`, since only approved
        landlords may create organisations."""
        fields.setdefault("phone", f"+250788{next(numbers):06d}")
        user = User.objects.create_user(**fields)
        if landlord:
            LandlordApplication.objects.create(
                user=user,
                organisation_name="Test homes",
                unit_count=1,
                area="Kigali",
                status=LandlordApplication.Status.APPROVED,
            )
        return user

    return make


@pytest.fixture
def make_organisation(make_user):
    """An organisation with an owner; returns (organisation, owner)."""

    def make(name="Kigali Homes"):
        owner = make_user()
        organisation = Organisation.objects.create(
            name=name, country=Country.objects.get(code="RW")
        )
        Membership.objects.create(organisation=organisation, user=owner, role=Role.OWNER)
        return organisation, owner

    return make


@pytest.fixture
def add_member(make_user):
    def add(organisation, role, user=None):
        user = user or make_user()
        return Membership.objects.create(organisation=organisation, user=user, role=role)

    return add


@pytest.fixture
def client_for():
    """An API client signed in as `user`, working in `organisation` when given."""

    def make(user, organisation=None):
        client = APIClient()
        client.force_authenticate(user)
        if organisation is not None:
            client.credentials(HTTP_X_ORGANISATION_ID=str(organisation.id))
        return client

    return make


def assign_buildings(membership, *buildings):
    """Staff see only the buildings assigned to them."""
    for building in buildings:
        BuildingAssignment.objects.create(
            organisation=membership.organisation, membership=membership, building=building
        )
