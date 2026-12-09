"""Who may add, change or remove members. Shared by the API and, later, by sync."""

from django.utils.translation import gettext_lazy as _
from rest_framework.exceptions import PermissionDenied, ValidationError

from organisations.models import LandlordApplication, Membership, Role
from organisations.roles import Permission

OWNER_ONLY = _("Only owners can give, change or remove the owner role.")


def check_can_add(actor, role):
    if role == Role.OWNER and not actor.can(Permission.GIVE_OWNER_ROLE):
        raise PermissionDenied(OWNER_ONLY, code="owner_only")


def check_can_change_role(actor, membership, new_role):
    """Must run inside a transaction: the last-owner check locks the owners' rows."""
    if Role.OWNER in (membership.role, new_role) and not actor.can(Permission.GIVE_OWNER_ROLE):
        raise PermissionDenied(OWNER_ONLY, code="owner_only")
    if membership.role == Role.OWNER and new_role != Role.OWNER:
        _ensure_another_owner_remains(membership)


def check_can_remove(actor, membership):
    """Must run inside a transaction: the last-owner check locks the owners' rows."""
    if membership.role == Role.OWNER and not actor.can(Permission.GIVE_OWNER_ROLE):
        raise PermissionDenied(OWNER_ONLY, code="owner_only")
    if membership.role == Role.OWNER:
        _ensure_another_owner_remains(membership)


def _ensure_another_owner_remains(membership):
    # Locking every owner row stops two simultaneous requests from removing the last two owners.
    owner_ids = list(
        Membership.objects.select_for_update()
        .filter(organisation_id=membership.organisation_id, role=Role.OWNER)
        .values_list("pk", flat=True)
    )
    if not [pk for pk in owner_ids if pk != membership.pk]:
        raise ValidationError(
            {"role": _("An organisation must keep at least one owner.")}, code="last_owner"
        )


def is_approved_landlord(user):
    return LandlordApplication.objects.filter(
        user=user, status=LandlordApplication.Status.APPROVED
    ).exists()


def check_is_approved_landlord(user):
    if not is_approved_landlord(user):
        raise PermissionDenied(
            _("Your landlord account is waiting for approval."), code="landlord_not_approved"
        )
