"""Audit events for organisation and membership changes."""

from audit import actions
from audit.services import changes_between, record


def organisation_snapshot(organisation):
    return {"name": organisation.name, "country": organisation.country_id}


def membership_snapshot(membership):
    return {"user": str(membership.user_id), "role": membership.role}


def organisation_created(request, organisation):
    record(
        actions.ORGANISATION_CREATED,
        target=organisation,
        organisation=organisation,
        request=request,
        changes=changes_between({}, organisation_snapshot(organisation)),
    )


def organisation_updated(request, organisation, before):
    changes = changes_between(before, organisation_snapshot(organisation))
    if changes:
        record(
            actions.ORGANISATION_UPDATED,
            target=organisation,
            organisation=organisation,
            request=request,
            changes=changes,
        )


def membership_created(request, membership):
    record(
        actions.MEMBERSHIP_CREATED,
        target=membership,
        organisation=membership.organisation,
        request=request,
        changes=changes_between({}, membership_snapshot(membership)),
    )


def membership_role_changed(request, membership, before):
    changes = changes_between(before, membership_snapshot(membership))
    if changes:
        record(
            actions.MEMBERSHIP_ROLE_CHANGED,
            target=membership,
            organisation=membership.organisation,
            request=request,
            changes=changes,
        )


def membership_deleted(request, membership):
    """Call before deleting: the record's ID is cleared once it is gone."""
    record(
        actions.MEMBERSHIP_DELETED,
        target=membership,
        organisation=membership.organisation,
        request=request,
        changes=changes_between(membership_snapshot(membership), {}),
    )
