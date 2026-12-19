"""Organisation and membership changes, shared by the API views and offline sync so both
apply the same rules, audit log and change events. Each runs in one transaction."""

from django.db import transaction
from rest_framework.exceptions import PermissionDenied

from audit.services import changes_between
from organisations import audit, rules
from organisations.models import Membership, Role
from organisations.permissions import MANAGERS_ONLY
from organisations.roles import MANAGING_ROLES
from sync.events import record_change
from sync.models import ChangeEvent

ORGANISATIONS = "organisations"
MEMBERSHIPS = "memberships"


def require_manager(actor):
    if not actor.can_manage:
        raise PermissionDenied(MANAGERS_ONLY, code="role_not_allowed")


def managers_of(organisation_id):
    return list(
        Membership.objects.filter(
            organisation_id=organisation_id, role__in=MANAGING_ROLES
        ).values_list("user_id", flat=True)
    )


@transaction.atomic
def create_organisation(request, serializer):
    """Only approved landlords create organisations (their first one comes with approval)."""
    rules.check_is_approved_landlord(request.user)
    return start_organisation(request, serializer.save(), request.user)


def start_organisation(request, organisation, owner):
    """Make `owner` the owner of a new organisation, with its audit and change events.
    The caller may be the owner or, for approvals, the platform team."""
    membership = Membership.objects.create(organisation=organisation, user=owner, role=Role.OWNER)
    organisation.my_role = Role.OWNER
    audit.organisation_created(request, organisation)
    audit.membership_created(request, membership)
    record_change(
        request,
        ORGANISATIONS,
        organisation.pk,
        ChangeEvent.Kind.CREATED,
        organisation_id=organisation.pk,
        fields=audit.organisation_snapshot(organisation),
        recipient_ids=(owner.pk,),
    )
    return organisation


@transaction.atomic
def update_organisation(request, actor, serializer):
    require_manager(actor)
    before = audit.organisation_snapshot(serializer.instance)
    organisation = serializer.save()
    audit.organisation_updated(request, organisation, before)
    changed = changes_between(before, audit.organisation_snapshot(organisation))
    if changed:
        record_change(
            request,
            ORGANISATIONS,
            organisation.pk,
            ChangeEvent.Kind.UPDATED,
            organisation_id=organisation.pk,
            fields=changed,
            recipient_ids=managers_of(organisation.pk),
        )
    return organisation


@transaction.atomic
def add_member(request, actor, serializer):
    require_manager(actor)
    rules.check_can_add(actor, serializer.validated_data["role"])
    membership = serializer.save(organisation=actor.organisation)
    audit.membership_created(request, membership)
    _membership_event(request, membership, ChangeEvent.Kind.CREATED, ["role", "user"])
    return membership


@transaction.atomic
def change_role(request, actor, serializer):
    require_manager(actor)
    new_role = serializer.validated_data.get("role", serializer.instance.role)
    rules.check_can_change_role(actor, serializer.instance, new_role)
    before = audit.membership_snapshot(serializer.instance)
    membership = serializer.save()
    audit.membership_role_changed(request, membership, before)
    changed = changes_between(before, audit.membership_snapshot(membership))
    if changed:
        _membership_event(request, membership, ChangeEvent.Kind.UPDATED, changed)
    return membership


@transaction.atomic
def remove_member(request, actor, membership):
    require_manager(actor)
    rules.check_can_remove(actor, membership)
    # Before deleting: the record's ID is cleared once it is gone.
    audit.membership_deleted(request, membership)
    _membership_event(request, membership, ChangeEvent.Kind.DELETED, ["role", "user"])
    membership.delete()


def _membership_event(request, membership, kind, fields):
    record_change(
        request,
        MEMBERSHIPS,
        membership.pk,
        kind,
        organisation_id=membership.organisation_id,
        fields=fields,
        recipient_ids=[*managers_of(membership.organisation_id), membership.user_id],
        record=membership,
    )
