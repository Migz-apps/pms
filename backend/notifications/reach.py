"""Whether a tenant can be reached by notifications, for their landlord's tenant page."""

from django.db.models import Q
from django.utils import timezone

from accounts.models import DeviceToken

NO_ACCOUNT, OFF, ON = "no_account", "off", "on"


def reach_of(tenant):
    """ON when a signed-in phone of theirs allows every essential notification; OFF when
    none does (or none reported yet); NO_ACCOUNT when they have no account in the app."""
    if tenant.user_id is None:
        return NO_ACCOUNT
    reachable = (
        DeviceToken.objects.filter(
            Q(expiry__isnull=True) | Q(expiry__gt=timezone.now()),
            user_id=tenant.user_id,
            notifications_on=True,
            essential_on=True,
        )
        .exclude(push_address="")
        .exists()
    )
    return ON if reachable else OFF
