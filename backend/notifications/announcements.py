"""Building announcements: owners and managers write to the tenants of one building or all
their buildings. Online only; sent once and never edited (a correction is a new one)."""

from django.db import transaction
from rest_framework.exceptions import PermissionDenied

from audit import actions
from audit.services import record
from notifications.kinds import Kind
from notifications.models import Announcement
from notifications.services import notify
from organisations.permissions import MANAGERS_ONLY
from organisations.roles import Permission
from tenancies.models import Lease


def require_sender(actor):
    if not actor.can(Permission.SEND_ANNOUNCEMENTS):
        raise PermissionDenied(MANAGERS_ONLY, code="role_not_allowed")


def recipients(organisation, building=None):
    """Accounts of the tenants with a running lease there (tenants without an account are
    reached once SMS exists)."""
    leases = Lease.objects.filter(
        organisation=organisation, ended_on__isnull=True, tenant__user__isnull=False
    )
    if building is not None:
        leases = leases.filter(unit__building=building)
    return sorted(set(leases.values_list("tenant__user_id", flat=True)))


@transaction.atomic
def send(request, actor, serializer):
    require_sender(actor)
    organisation = actor.organisation
    building = serializer.validated_data.get("building")
    people = recipients(organisation, building)
    announcement = serializer.save(
        organisation=organisation,
        all_buildings=building is None,
        building_name="" if building is None else building.name,
        sent_by=request.user,
        recipient_count=len(people),
    )
    notify(
        people,
        Kind.ANNOUNCEMENT,
        {
            "title": announcement.title,
            "body": announcement.body,
            "organisation_name": organisation.name,
            "building_name": announcement.building_name,
            "audience": "tenant",
        },
        organisation_id=organisation.pk,
        target=("announcements", announcement.pk),
    )
    record(
        actions.ANNOUNCEMENT_SENT,
        target=announcement,
        request=request,
        organisation=organisation,
        changes={"building": [None, announcement.building_name or "all"]},
    )
    return announcement


def latest_for(organisation):
    return Announcement.objects.filter(organisation=organisation).select_related("building")
