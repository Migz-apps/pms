"""Invitation codes: a landlord gives a tenant a code, and the tenant joins from the app with
it. Only a keyed hash of the code is stored; it works once, for 7 days. Wrong codes are
limited per person and hour, so codes cannot be guessed."""

import secrets
from datetime import timedelta

from django.db import transaction
from django.utils import timezone
from django.utils.translation import gettext_lazy as _
from rest_framework.exceptions import Throttled, ValidationError

from accounts.encryption import keyed_hash
from audit import actions
from console.rules import check_not_platform_account
from tenancies import audit, linking
from tenancies.models import InvitationTry, TenantInvitation
from tenancies.services import require_tenant_manager

CODE_LENGTH = 8
# No 0/O, 1/I/L or 5/S: codes are read out and typed by hand.
CODE_ALPHABET = "ABCDEFGHJKMNPQRTUVWXYZ2346789"
LIFETIME = timedelta(days=7)
WRONG_TRIES_PER_HOUR = 10
ONE_HOUR = timedelta(hours=1)
INVALID = _("This code does not work. Check it, or ask your landlord for a new one.")


class TooManyTries(Throttled):
    default_code = "too_many_invitation_tries"
    default_detail = _("Too many wrong codes. Try again later.")


def _hash(code):
    return keyed_hash("invitation", code)


def normalise(code):
    """As typed: any case, with spaces or dashes."""
    return "".join(character for character in code.upper() if character.isalnum())


@transaction.atomic
def create(request, actor, tenant):
    """A new code for `tenant` (shown once); any earlier one stops working."""
    require_tenant_manager(actor)
    if tenant.user_id is not None:
        raise ValidationError(
            {"tenant": _("This tenant already uses the app.")}, code="already_linked"
        )
    if tenant.archived_at is not None:
        raise ValidationError({"tenant": _("Restore this tenant first.")}, code="archived")
    now = timezone.now()
    TenantInvitation.objects.filter(
        tenant=tenant, used_at__isnull=True, cancelled_at__isnull=True
    ).update(cancelled_at=now, updated_at=now)
    code = "".join(secrets.choice(CODE_ALPHABET) for _ in range(CODE_LENGTH))
    invitation = TenantInvitation.objects.create(
        organisation=tenant.organisation,
        tenant=tenant,
        code_hash=_hash(code),
        expires_at=now + LIFETIME,
        created_by=request.user,
    )
    audit.event(actions.TENANT_INVITATION_CREATED, request, tenant)
    return invitation, code


@transaction.atomic
def cancel(request, actor, invitation):
    require_tenant_manager(actor)
    if invitation.used_at is None and invitation.cancelled_at is None:
        invitation.cancelled_at = timezone.now()
        invitation.save(update_fields=["cancelled_at", "updated_at"])
        audit.event(actions.TENANT_INVITATION_CANCELLED, request, invitation.tenant)


def redeem(request, code):
    """Links the caller to the tenant record the code was made for."""
    user = request.user
    check_not_platform_account(user)
    recent = InvitationTry.objects.filter(user=user, created_at__gte=timezone.now() - ONE_HOUR)
    if recent.count() >= WRONG_TRIES_PER_HOUR:
        raise TooManyTries(wait=int(ONE_HOUR.total_seconds()))
    with transaction.atomic():
        invitation = (
            TenantInvitation.objects.select_for_update()
            .select_related("tenant", "organisation")
            .filter(
                code_hash=_hash(normalise(code)),
                used_at__isnull=True,
                cancelled_at__isnull=True,
                expires_at__gt=timezone.now(),
                organisation__closed_at__isnull=True,
            )
            .first()
        )
        if invitation is not None:
            tenant = linking.link(request, invitation.tenant, user)
            invitation.used_at = timezone.now()
            invitation.save(update_fields=["used_at", "updated_at"])
            audit.event(actions.TENANT_INVITATION_REDEEMED, request, tenant)
            return tenant
    # Counted outside the transaction above, so the try is kept even though nothing joined.
    InvitationTry.objects.create(user=user)
    raise ValidationError({"code": INVALID}, code="invalid_invitation")
