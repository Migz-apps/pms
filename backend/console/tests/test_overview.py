"""The Overview page: what the platform holds now, its growth, and the daily figures."""

import io

import pytest
from django.core.management import call_command
from django.urls import reverse
from django.utils import timezone

from accounts.models import DeviceToken, User
from console.models import DailyStat
from console.tests.conftest import console_client
from organisations.models import LandlordApplication, Organisation
from properties.models import Building, Unit
from tenancies.models import Tenant

pytestmark = pytest.mark.django_db


@pytest.fixture
def platform(make_member):
    """One landlord with a building of two units and a tenant record, one signed-in phone."""
    landlord = User.objects.create_user(phone="+250788390001")
    LandlordApplication.objects.create(
        user=landlord,
        organisation_name="Homes",
        unit_count=2,
        area="Kigali",
        status=LandlordApplication.Status.APPROVED,
    )
    organisation = Organisation.objects.create(name="Homes", country_id="RW")
    building = Building.objects.create(organisation=organisation, name="House", address="KG 1 Ave")
    for name in ("A", "B"):
        Unit.objects.create(
            organisation=organisation, building=building, name=name, unit_type="room"
        )
    Tenant.objects.create(organisation=organisation, full_name="Tenant")
    DeviceToken.objects.create(user=landlord)
    return console_client(make_member())


def test_the_overview_counts_without_the_platform_team(platform):
    page = platform.get(reverse("console-overview")).json()

    now = page["now"]
    assert (now["accounts"], now["landlords"], now["organisations"]) == (1, 1, 1)
    assert (now["buildings"], now["units"], now["units_let"], now["tenants"]) == (1, 2, 0, 1)
    assert (now["active_1d"], now["active_30d"]) == (1, 1)
    this_month = page["months"][-1]
    assert len(page["months"]) == 12
    assert this_month["month"] == timezone.localdate().isoformat()[:7]
    assert (this_month["sign_ups"], this_month["units"]) == (1, 2)
    assert this_month["active_people"] is None


def test_the_daily_figures_are_kept_once_a_day(platform):
    call_command("record_daily_stats", stdout=io.StringIO())
    call_command("record_daily_stats", stdout=io.StringIO())

    stat = DailyStat.objects.get()
    assert (stat.day, stat.accounts, stat.active_30d) == (timezone.localdate(), 1, 1)
    page = platform.get(reverse("console-overview")).json()
    assert page["months"][-1]["active_people"] == 1


def test_earnings_wait_for_online_payments(platform):
    page = platform.get(reverse("console-earnings")).json()

    assert (page["platform_fees"], page["subscriptions"]) == (None, None)
    assert page["in_app_payments"] == 0
    assert len(page["months"]) == 12
