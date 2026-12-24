"""Invitations to join an organisation, for a phone number or an email. Owners and managers
invite; the person accepts after signing in with that number or email, which proves it is
theirs. Creating one never says whether an account uses the contact. Each runs in one
transaction."""

import uuid
from datetime import timedelta

from django.db import transaction
from django.utils import timezone
from django.utils.translation import gettext_lazy as _
from rest_framework.exceptions import NotFound, Throttled, ValidationError

from accounts.encryption import contact_fingerprint
from accounts.models import User
from audit import actions
from console.rules import check_not_platform_account
from notifications.kinds import Kind
from notifications.services import notify
from organisations import audit, rules
from organisations.models import BuildingAssignment, MemberInvitation, Membership, Role
from organisations.services import membership_event, require_manager
from sync.models import ChangeEvent

LIFETIME = timedelta(days=7)
PER_DAY = 30


class TooManyInvitations(Throttled):
    default_code = "too_many_invitations"
    default_detail = _("Too many invitations today. Try again tomorrow.")


def fingerprint_of(contact):
    return contact_fingerprint("email" if "@" in contact else "phone", contact)


def is_open(invitation, now):
    return (
        invitation.accepted_at is None
        and invitation.declined_at is None
        and invitation.cancelled_at is None
        and invitation.expires_at > now
    )


@transaction.atomic
def invite(request, actor, serializer):
    """`serializer` holds the contact already in international format or lower case."""
    require_manager(actor)
    data = serializer.validated_data
    rules.check_can_add(actor, data["role"])
    organisation = actor.organisation
    fingerprint = fingerprint_of(data["contact"])
    field = "email" if "@" in data["contact"] else "phone"
    if Membership.objects.filter(
        organisation=organisation, **{f"user__{field}_fingerprint": fingerprint}
    ).exists():
        raise ValidationError(
            {"contact": _("This person is already a member.")}, code="already_member"
        )
    now = timezone.now()
    today = MemberInvitation.objects.filter(
        organisation=organisation, created_at__gte=now - timedelta(days=1)
    )
    if today.count() >= PER_DAY:
        raise TooManyInvitations
    # A new invitation replaces any earlier one still open for the same contact.
    MemberInvitation.objects.filter(
        organisation=organisation,
        contact_fingerprint=fingerprint,
        accepted_at__isnull=True,
        declined_at__isnull=True,
        cancelled_at__isnull=True,
    ).update(cancelled_at=now, updated_at=now)
    invitation = serializer.save(
        organisation=organisation,
        contact_fingerprint=fingerprint,
        expires_at=now + LIFETIME,
        created_by=request.user,
    )
    audit.invitation(request, actions.MEMBER_INVITATION_CREATED, invitation)
    invited = User.objects.filter(**{f"{field}_fingerprint": fingerprint}).first()
    if invited is not None:
        notify(
            [invited.pk],
            Kind.MEMBER_INVITED,
            {"organisation_name": organisation.name, "role": invitation.role},
        )
    return invitation


@transaction.atomic
def cancel(request, actor, invitation):
    require_manager(actor)
    rules.check_can_add(actor, invitation.role)
    if not is_open(invitation, timezone.now()):
        raise ValidationError(
            {"invitation": _("This invitation is no longer open.")}, code="not_open"
        )
    invitation.cancelled_at = timezone.now()
    invitation.save(update_fields=("cancelled_at", "updated_at"))
    audit.invitation(request, actions.MEMBER_INVITATION_CANCELLED, invitation)


def for_person(user):
    """The open invitations for `user`'s own phone number or email."""
    fingerprints = [fp for fp in (user.phone_fingerprint, user.email_fingerprint) if fp]
    return MemberInvitation.objects.filter(
        contact_fingerprint__in=fingerprints,
        accepted_at__isnull=True,
        declined_at__isnull=True,
        cancelled_at__isnull=True,
        expires_at__gt=timezone.now(),
        organisation__closed_at__isnull=True,
    )


def _locked(user, invitation_id):
    try:
        uuid.UUID(str(invitation_id))
    except ValueError:
        raise NotFound(code="invitation_not_found") from None
    invitation = (
        for_person(user)
        .select_for_update(of=("self",))
        .select_related("organisation")
        .filter(pk=invitation_id)
        .first()
    )
    if invitation is None:
        raise NotFound(code="invitation_not_found")
    return invitation


@transaction.atomic
def accept(request, invitation_id):
    """Makes the caller a member, with the invitation's role, job title and buildings."""
    check_not_platform_account(request.user)
    invitation = _locked(request.user, invitation_id)
    organisation = invitation.organisation
    if Membership.objects.filter(organisation=organisation, user=request.user).exists():
        raise ValidationError({"invitation": _("You are already a member.")}, code="already_member")
    membership = Membership.objects.create(
        organisation=organisation,
        user=request.user,
        role=invitation.role,
        job_title=invitation.job_title,
    )
    if invitation.role == Role.STAFF:
        BuildingAssignment.objects.bulk_create(
            BuildingAssignment(organisation=organisation, membership=membership, building=building)
            for building in invitation.buildings.filter(organisation=organisation)
        )
    invitation.accepted_at = timezone.now()
    invitation.save(update_fields=("accepted_at", "updated_at"))
    audit.invitation(request, actions.MEMBER_INVITATION_ACCEPTED, invitation)
    audit.membership_created(request, membership)
    membership_event(request, membership, ChangeEvent.Kind.CREATED, ["role", "user"])
    return membership


@transaction.atomic
def decline(request, invitation_id):
    invitation = _locked(request.user, invitation_id)
    invitation.declined_at = timezone.now()
    invitation.save(update_fields=("declined_at", "updated_at"))
    audit.invitation(request, actions.MEMBER_INVITATION_DECLINED, invitation)
