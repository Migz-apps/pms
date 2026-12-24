"""App versions: the versions in use per week (summarise_app_versions), and the minimum build
per platform below which the phone app is asked to update."""

from datetime import timedelta

from django.db import transaction
from rest_framework import serializers
from rest_framework.exceptions import ValidationError
from rest_framework.response import Response

from audit import actions
from audit.services import record
from console import versions
from console.models import AppPlatform, AppVersionCount, AppVersionPolicy
from console.permissions import ConsoleView
from console.roles import PlatformPermission

HISTORY_WEEKS = 12
ABOVE_NEWEST = "No device has reported this build or a newer one: it would stop every phone."


def _count(row):
    return {
        "platform": row.platform,
        "version": row.version,
        "build": row.build,
        "devices": row.devices,
    }


def _minimum(policy):
    if policy is None:
        return None
    return {
        "build": policy.minimum_build,
        "version": policy.minimum_version,
        "set_at": policy.updated_at,
        "set_by": policy.set_by.full_name if policy.set_by else None,
    }


def versions_page():
    latest = AppVersionCount.objects.order_by("-week").values_list("week", flat=True).first()
    history = []
    if latest is not None:
        since = latest - timedelta(weeks=HISTORY_WEEKS - 1)
        weeks = {}
        for row in AppVersionCount.objects.filter(week__gte=since).order_by("week", "-devices"):
            weeks.setdefault(row.week, []).append(_count(row))
        history = [{"week": week, "counts": counts} for week, counts in weeks.items()]
    policies = AppVersionPolicy.objects.select_related("set_by").in_bulk(field_name="platform")
    return {
        "week": latest,
        "history": history,
        "minimums": {platform: _minimum(policies.get(platform)) for platform in AppPlatform},
        "newest_builds": versions.newest_builds(),
    }


class AppVersionsView(ConsoleView):
    def get(self, request):
        return Response(versions_page())


class MinimumSerializer(serializers.Serializer):
    platform = serializers.ChoiceField(choices=AppPlatform.choices)
    # Null removes the minimum.
    build = serializers.IntegerField(min_value=1, allow_null=True)
    version = serializers.CharField(max_length=32, required=False, allow_blank=True)


class MinimumVersionView(ConsoleView):
    """PUT {platform, build, version}: apps of that platform older than `build` are asked to
    update; a build no device has reached is refused. {build: null} removes the minimum."""

    platform_permission = PlatformPermission.SET_MINIMUM_VERSION

    @transaction.atomic
    def put(self, request):
        serializer = MinimumSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        platform = serializer.validated_data["platform"]
        build = serializer.validated_data["build"]
        policy = AppVersionPolicy.objects.select_for_update().filter(platform=platform).first()
        before = policy.minimum_build if policy else None
        if build is None:
            if policy is not None:
                record(
                    actions.MINIMUM_VERSION_SET,
                    target=policy,
                    request=request,
                    changes={"minimum_build": [before, None]},
                )
                policy.delete()
        else:
            newest = versions.newest_builds().get(platform)
            if newest is None or build > newest:
                raise ValidationError({"build": ABOVE_NEWEST}, code="above_newest_build")
            policy, _ = AppVersionPolicy.objects.update_or_create(
                platform=platform,
                defaults={
                    "minimum_build": build,
                    "minimum_version": serializer.validated_data.get("version") or str(build),
                    "set_by": request.user,
                },
            )
            record(
                actions.MINIMUM_VERSION_SET,
                target=policy,
                request=request,
                changes={"minimum_build": [before, build]},
            )
        transaction.on_commit(versions.forget_cached_minimums)
        return Response(versions_page())
