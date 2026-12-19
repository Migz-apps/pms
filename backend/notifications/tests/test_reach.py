"""Whether a tenant gets notifications, shown on the landlord's tenant page."""

import pytest
from django.urls import reverse

from accounts.models import DeviceToken


def reach(client, tenant):
    return client.get(reverse("tenant-reach", args=[tenant.pk]))


@pytest.mark.django_db
def test_a_tenant_without_an_account_cannot_be_reached(landlord, tenant):
    assert reach(landlord.client, tenant).json() == {"reach": "no_account"}


@pytest.mark.django_db
@pytest.mark.parametrize(
    ("push_settings", "expected"),
    [
        ({"push_address": "fid-1", "notifications_on": True, "essential_on": True}, "on"),
        ({"push_address": "fid-1", "notifications_on": True, "essential_on": False}, "off"),
        ({"push_address": "fid-1", "notifications_on": False, "essential_on": False}, "off"),
        ({"push_address": "", "notifications_on": None, "essential_on": None}, "off"),
    ],
    ids=["all on", "essential off", "all off", "not reported"],
)
def test_a_tenant_is_reachable_when_a_phone_allows_every_essential_kind(
    landlord, renter, tenant, push_settings, expected
):
    device, _ = DeviceToken.objects.create(user=renter)
    DeviceToken.objects.filter(pk=device.pk).update(**push_settings)

    assert reach(landlord.client, tenant).json() == {"reach": expected}


@pytest.mark.django_db
def test_staff_cannot_see_it(staff_client, tenant):
    assert reach(staff_client, tenant).status_code == 403
