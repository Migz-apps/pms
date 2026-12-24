"""The platform team: owners and support. Only the founding owner adds, changes and removes
members; every change is audited. A new member has no password: they choose it at their first
sign-in, after a code proves the phone or email is theirs."""

from django.db import transaction
from rest_framework.exceptions import ValidationError

from accounts import codes
from accounts.models import User
from audit import actions
from audit.services import record
from console.models import PlatformMember
from console.permissions import member_of
from console.rules import has_other_roles
from console.signin import find_account

ALREADY_IN_TEAM = "This account is already in the platform team."
HAS_OTHER_ROLES = (
    "This account is a landlord, tenant or staff member, or asked to be one. "
    "Use another phone number or email."
)
NOT_USABLE = "This account is closed or being deleted."
FOUNDING_OWNER_STAYS = "The founding owner stays an owner; run create_platform_owner to change it."


def team():
    return PlatformMember.objects.select_related("user").order_by("created_at")


@transaction.atomic
def add(request, full_name, identifier, role):
    field, destination = codes.normalized_destination(identifier)
    user = find_account(identifier)
    if user is None:
        user = User.objects.create_user(**{field: destination}, full_name=full_name)
    else:
        check_can_join(user)
        user.full_name = user.full_name or full_name
        user.set_unusable_password()
        user.save(update_fields=("full_name", "password", "updated_at"))
    member = PlatformMember.objects.create(user=user, role=role, added_by=request.user)
    record(
        actions.PLATFORM_MEMBER_ADDED,
        target=member,
        request=request,
        changes={"role": [None, role]},
    )
    return member


def check_can_join(user):
    """Raises unless an existing account may become a team account."""
    if member_of(user) is not None:
        raise ValidationError({"identifier": ALREADY_IN_TEAM}, code="already_in_team")
    if has_other_roles(user):
        raise ValidationError({"identifier": HAS_OTHER_ROLES}, code="has_other_roles")
    if not user.is_active or user.deletion_requested_at or user.deleted_at:
        raise ValidationError({"identifier": NOT_USABLE}, code="account_not_usable")


@transaction.atomic
def change_role(request, member, role):
    _check_not_founding_owner(member)
    before = member.role
    if role == before:
        return member
    member.role = role
    member.save(update_fields=("role", "updated_at"))
    record(
        actions.PLATFORM_MEMBER_ROLE_CHANGED,
        target=member,
        request=request,
        changes={"role": [before, role]},
    )
    return member


@transaction.atomic
def remove(request, member):
    """The account stays, without a password: every console session it had ends."""
    _check_not_founding_owner(member)
    _end_sign_in(member.user)
    record(
        actions.PLATFORM_MEMBER_REMOVED,
        target=member,
        request=request,
        changes={"role": [member.role, None]},
    )
    member.delete()


@transaction.atomic
def reset_sign_in(request, member):
    """Ends the member's sessions; they choose a new password at their next sign-in."""
    _check_not_founding_owner(member)
    _end_sign_in(member.user)
    record(actions.PLATFORM_SIGN_IN_RESET, target=member, request=request)


def _end_sign_in(user):
    # Sessions are tied to the password: without one, every session of the account ends.
    user.set_unusable_password()
    user.save(update_fields=("password", "updated_at"))


def _check_not_founding_owner(member):
    if member.is_founding_owner:
        raise ValidationError(FOUNDING_OWNER_STAYS, code="founding_owner")
