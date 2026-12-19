import pytest

from billing.tests import conftest as billing_fixtures
from notifications.models import Notification
from organisations.models import Role

# The organisation, property, tenancy and billing fixtures, shared with these tests.
make_user = billing_fixtures.make_user
make_organisation = billing_fixtures.make_organisation
add_member = billing_fixtures.add_member
client_for = billing_fixtures.client_for
landlord = billing_fixtures.landlord
staff_client = billing_fixtures.staff_client
make_building = billing_fixtures.make_building
make_unit = billing_fixtures.make_unit
make_floor = billing_fixtures.make_floor
make_tenant = billing_fixtures.make_tenant
make_lease = billing_fixtures.make_lease
unit = billing_fixtures.unit
tenant = billing_fixtures.tenant
lease = billing_fixtures.lease
billed_lease = billing_fixtures.billed_lease
billing_day = billing_fixtures.billing_day
money = billing_fixtures.money
DAY = billing_fixtures.DAY


@pytest.fixture
def renter(make_user, tenant):
    """The tenant's own account, linked to the landlord's tenant record. Ask for it before
    the lease fixtures, so the tenant hears about the lease's first rent."""
    user = make_user(landlord=False, full_name="Aline Uwase")
    tenant.user = user
    tenant.save(update_fields=["user", "updated_at"])
    return user


@pytest.fixture
def manager(landlord, add_member):
    return add_member(landlord.organisation, Role.MANAGER).user


def inbox(user, kind=None):
    notifications = Notification.objects.filter(recipient=user).order_by("created_at")
    return list(notifications if kind is None else notifications.filter(kind=kind))


def kinds(user):
    return [notification.kind for notification in inbox(user)]
