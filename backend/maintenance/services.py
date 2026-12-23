"""Reporting repairs and acting on them, shared by the members' API, the tenant pages and
offline sync, so all apply the same rules, audit log and change events. Each runs in one
transaction."""

from django.db import transaction
from django.db.models import Q
from django.utils.translation import gettext_lazy as _
from rest_framework.exceptions import PermissionDenied

from audit.services import changes_between
from maintenance import audit, workflow
from maintenance.models import RepairPhoto, RepairRequest, RepairUpdate
from organisations.buildings import works_in
from organisations.models import BuildingAssignment
from organisations.roles import Permission
from organisations.services import managers_of
from sync.events import record_change
from sync.models import ChangeEvent
from tenancies.models import Lease

Kind = RepairUpdate.Kind

NOT_YOUR_BUILDING = _("Report problems in the buildings you work in.")

# Sync entity names, as phones know them.
ENTITIES = {
    RepairRequest: "repair_requests",
    RepairUpdate: "repair_updates",
    RepairPhoto: "repair_photos",
}


def running_lease(unit):
    """The lease running in `unit` now, if any: its tenant follows repairs reported there."""
    if unit is None:
        return None
    return Lease.objects.filter(unit=unit, ended_on__isnull=True).first()


def involving(user, path=""):
    """Repairs `user` reported, acted on or was ever assigned. `path` leads from the queried
    records to their repair, for example "repair__"."""
    touched = RepairUpdate.objects.filter(Q(by=user) | Q(assignee=user)).values("repair_id")
    return (
        Q(**{f"{path}reported_by": user})
        | Q(**{f"{path}assignee": user})
        | Q(**{f"{path}id__in": touched})
    )


def visible_to(queryset, user, membership, path=""):
    """Every repair for owners and managers; for staff, the repairs of the buildings they
    work in and the repairs involving them."""
    if membership.can(Permission.MANAGE_REPAIRS):
        return queryset
    mine = BuildingAssignment.objects.filter(membership=membership).values("building_id")
    return queryset.filter(involving(user, path) | Q(**{f"{path}building__in": mine}))


def locked(repair):
    """The repair, locked until the transaction ends, so two actions at once cannot both
    start from the same status."""
    return (
        RepairRequest.objects.select_for_update(of=("self",))
        .select_related("lease__tenant", "organisation")
        .get(pk=repair.pk)
    )


@transaction.atomic
def report(request, actor, serializer):
    """By a member, for a unit or a building's common areas. The unit's running lease is
    linked, so its tenant follows the repair. Staff report in the buildings they work in."""
    if not works_in(actor, serializer.validated_data["building"].pk):
        raise PermissionDenied(NOT_YOUR_BUILDING, code="not_your_building")
    repair = serializer.save(
        organisation=actor.organisation,
        lease=running_lease(serializer.validated_data.get("unit")),
        reported_by=request.user,
    )
    return _reported(request, repair)


@transaction.atomic
def report_for_tenant(request, serializer):
    """By a tenant, for the unit of one of their running leases (the serializer's lease)."""
    lease = serializer.validated_data["lease"]
    repair = serializer.save(
        organisation_id=lease.organisation_id,
        building_id=lease.unit.building_id,
        unit_id=lease.unit_id,
        reported_by=request.user,
    )
    return _reported(request, repair)


def _reported(request, repair):
    update = RepairUpdate.objects.create(
        organisation_id=repair.organisation_id, repair=repair, kind=Kind.REPORTED, by=request.user
    )
    audit.action(request, update)
    notify(request, update)
    return repair


@transaction.atomic
def edit(request, actor, serializer):
    """Changes the details (category, urgency, description, access): owners and managers,
    until the repair is confirmed or cancelled."""
    repair = locked(serializer.instance)
    workflow.check(Kind.CHANGED, repair.status, workflow.roles_of(repair, request.user, actor))
    before = audit.snapshot(repair)
    serializer.instance = repair
    repair = serializer.save()
    changes = changes_between(before, audit.snapshot(repair))
    if changes:
        update = RepairUpdate.objects.create(
            organisation_id=repair.organisation_id,
            repair=repair,
            kind=Kind.CHANGED,
            changes=changes,
            by=request.user,
        )
        audit.action(request, update)
        notify(request, update)
    return repair


def already_applied(organisation_id, client_id):
    if client_id is None:
        return None
    return RepairUpdate.objects.filter(organisation_id=organisation_id, client_id=client_id).first()


@transaction.atomic
def act(request, repair, data, *, actor=None, client_id=None):
    """One action on a repair by the caller (`data`: kind, note, and the assignee or worker
    for "assigned", the rating for "confirmed"). `actor` is the caller's membership when
    they are a member. Returns the new step of its history."""
    existing = already_applied(repair.organisation_id, client_id)
    if existing is not None:
        return existing
    repair = locked(repair)
    kind = data["kind"]
    roles = workflow.roles_of(repair, request.user, actor)
    repair.status = workflow.check(kind, repair.status, roles)
    update = RepairUpdate(
        organisation_id=repair.organisation_id,
        repair=repair,
        kind=kind,
        note=data.get("note", ""),
        by=request.user,
        client_id=client_id,
    )
    if kind == Kind.ASSIGNED:
        repair.assignee = update.assignee = data.get("assignee")
        repair.worker_name = update.worker_name = data.get("worker_name", "")
        repair.worker_phone = data.get("worker_phone") or None
    if kind == Kind.CONFIRMED:
        repair.rating = update.rating = data.get("rating")
        repair.rating_comment = update.note
    repair.save()
    update.save()
    audit.action(request, update)
    notify(request, update)
    return update


def involved(repair):
    """Everyone a repair concerns: the owners and managers, its tenant, whoever reported it,
    and everyone it was ever assigned to."""
    people = {*managers_of(repair.organisation_id), repair.reported_by_id, repair.assignee_id}
    if repair.lease_id is not None:
        people.add(repair.lease.tenant.user_id)
    people.update(
        RepairUpdate.objects.filter(repair=repair, assignee__isnull=False).values_list(
            "assignee_id", flat=True
        )
    )
    return [pk for pk in people if pk is not None]


def notify(request, record, kind=ChangeEvent.Kind.CREATED):
    """A change event for a step of a repair's history or a photo, for everyone involved."""
    record_change(
        request,
        ENTITIES[type(record)],
        record.pk,
        kind,
        organisation_id=record.organisation_id,
        fields=["kind"] if isinstance(record, RepairUpdate) else ["stage"],
        recipient_ids=involved(record.repair),
        record=record,
    )
