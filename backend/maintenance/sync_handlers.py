"""Repairs on phones: every repair for owners and managers, and for staff the repairs they
reported, acted on or were ever assigned. Repairs are reported and acted on offline; an
action keeps the phone's ID so one sent again is never applied twice. Photos are uploaded
online only. Registered in sync.handlers."""

from django.db.models import Q

from maintenance import services
from maintenance.models import RepairPhoto, RepairRequest, RepairUpdate
from maintenance.serializers import (
    RepairPhotoSerializer,
    RepairRequestSerializer,
    RepairUpdateSerializer,
)
from notifications import repair_rules
from organisations.models import Membership
from organisations.roles import Permission, roles_with
from organisations.scoping import find_membership
from sync.handler_base import Handler, organisation_id_from

DETAILS = frozenset({"category", "urgency", "description", "may_enter", "visit_times"})


class RepairRecordsHandler(Handler):
    model = None
    # How the records lead to their repair, for staff (services.involving).
    repair_path = ""
    # The people whose names come with each record.
    people = ()

    def queryset(self, user, organisation_ids):
        managing = Membership.objects.filter(
            user=user,
            organisation_id__in=organisation_ids,
            role__in=roles_with(Permission.MANAGE_REPAIRS),
        ).values("organisation_id")
        return (
            self.model.objects.filter(organisation_id__in=organisation_ids)
            .filter(Q(organisation_id__in=managing) | services.involving(user, self.repair_path))
            .select_related(*self.people)
        )

    def snapshot_filter(self, organisation_ids):
        return {"organisation_id__in": organisation_ids}

    def _serializer(self, request, organisation, **kwargs):
        return self.serializer_class(
            context={"request": request, "organisation": organisation}, **kwargs
        )


class RepairRequestHandler(RepairRecordsHandler):
    entity = "repair_requests"
    model = RepairRequest
    serializer_class = RepairRequestSerializer
    creatable = DETAILS | {"building", "unit"}
    editable = DETAILS
    references = frozenset({"building", "unit"})
    people = ("reported_by", "assignee")

    def create(self, request, values, organisation_id):
        actor = find_membership(request.user, organisation_id_from(organisation_id))
        serializer = self._serializer(request, actor.organisation, data=values)
        serializer.is_valid(raise_exception=True)
        return services.report(request, actor, serializer)

    def update(self, request, instance, values):
        actor = find_membership(request.user, instance.organisation_id)
        serializer = self._serializer(
            request, actor.organisation, instance=instance, data=values, partial=True
        )
        serializer.is_valid(raise_exception=True)
        return services.edit(request, actor, serializer)


class RepairUpdateHandler(RepairRecordsHandler):
    """Each new one is an action on a repair, checked against where the repair stands on the
    server: an action made offline after the repair moved on is refused, and its author is
    told."""

    entity = "repair_updates"
    model = RepairUpdate
    serializer_class = RepairUpdateSerializer
    repair_path = "repair__"
    creatable = frozenset(
        {"repair", "kind", "note", "assignee", "worker_name", "worker_phone", "rating"}
    )
    references = frozenset({"repair"})
    keeps_client_id = True
    people = ("by", "assignee")

    def create(self, request, values, organisation_id):
        client_id = values.pop("client_id", None)
        actor = find_membership(request.user, organisation_id_from(organisation_id))
        existing = services.already_applied(actor.organisation_id, client_id)
        if existing is not None:
            # Sent again, even long after: the action already applied, never a second time.
            return existing
        serializer = self._serializer(request, actor.organisation, data=values)
        serializer.is_valid(raise_exception=True)
        data = serializer.validated_data
        return services.act(request, data["repair"], data, actor=actor, client_id=client_id)

    def refused(self, request, mutation):
        if mutation["op"] == "create":
            repair_rules.action_refused(request.user, mutation)


class RepairPhotoHandler(RepairRecordsHandler):
    """Read only: photos are uploaded and removed online."""

    entity = "repair_photos"
    model = RepairPhoto
    serializer_class = RepairPhotoSerializer
    repair_path = "repair__"
