"""Phone app versions: the version each device last told the server, the weekly count of the
versions in use, and the minimum version below which the app is asked to update.

The app tells its version when it changes and at least weekly, never with every request. The
minimum is checked against the device's stored version, so refusing an old app costs no query
except a minimum read at most once a minute per server process.
"""

import time
from datetime import timedelta

from django.db.models import Count, Max
from django.utils import timezone
from django.utils.translation import gettext_lazy as _
from rest_framework import status
from rest_framework.exceptions import APIException

from accounts.models import DeviceToken
from console.models import AppVersionCount, AppVersionPolicy

MINIMUM_CACHE_SECONDS = 60
# Devices used in this many days count as "in use".
IN_USE_DAYS = 30
# Device tokens live this long after their last use (REST_KNOX TOKEN_TTL).
TOKEN_LIFETIME = timedelta(days=90)

_minimums = {"read_at": None, "builds": {}}


class UpdateRequired(APIException):
    status_code = status.HTTP_426_UPGRADE_REQUIRED
    default_code = "app_update_required"
    default_detail = _("This version of the app is too old. Update it to continue.")


def forget_cached_minimums():
    _minimums["read_at"] = None


def minimum_builds():
    """{platform: minimum build}, read again at most once a minute."""
    now = time.monotonic()
    if _minimums["read_at"] is None or now - _minimums["read_at"] > MINIMUM_CACHE_SECONDS:
        _minimums["builds"] = dict(
            AppVersionPolicy.objects.values_list("platform", "minimum_build")
        )
        _minimums["read_at"] = now
    return _minimums["builds"]


def check_minimum(device):
    """Raises UpdateRequired when the device's app is older than its platform's minimum.
    Devices that never told their version are let through."""
    if device.app_build is None or not device.app_platform:
        return
    minimum = minimum_builds().get(device.app_platform)
    if minimum is not None and device.app_build < minimum:
        raise UpdateRequired


def is_below_minimum(device):
    try:
        check_minimum(device)
    except UpdateRequired:
        return True
    return False


def used_since(days, now=None):
    """Devices used in the last `days` days: a token's expiry moves on with each use."""
    now = now or timezone.now()
    return DeviceToken.objects.filter(expiry__gte=now - timedelta(days=days) + TOKEN_LIFETIME)


def newest_builds():
    """{platform: newest build any device reported}: a minimum above it would stop everyone."""
    rows = (
        DeviceToken.objects.exclude(app_platform="")
        .values("app_platform")
        .annotate(newest=Max("app_build"))
    )
    return {row["app_platform"]: row["newest"] for row in rows}


def week_of(day):
    return day - timedelta(days=day.weekday())


def summarise(now=None):
    """Counts the devices in use per app version for this week, replacing an earlier count of
    the same week. Returns the number of rows written."""
    now = now or timezone.now()
    week = week_of(timezone.localdate(now))
    rows = (
        used_since(IN_USE_DAYS, now)
        .values("app_platform", "app_version", "app_build")
        .annotate(devices=Count("pk"))
    )
    AppVersionCount.objects.filter(week=week).delete()
    counts = AppVersionCount.objects.bulk_create(
        AppVersionCount(
            week=week,
            platform=row["app_platform"],
            version=row["app_version"],
            build=row["app_build"],
            devices=row["devices"],
        )
        for row in rows
    )
    return len(counts)
