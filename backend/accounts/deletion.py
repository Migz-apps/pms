"""Account deletion: asked for in the app, carried out 30 days later unless the person signs
in again (which cancels it). Personal details are then erased; the account row stays so
money and audit records keep pointing at "a deleted user"."""

import logging
from datetime import timedelta

from django.db import transaction
from django.db.models import Count, Q
from django.utils import timezone
from django.utils.translation import gettext_lazy as _
from rest_framework.exceptions import ValidationError

from accounts.models import SignInCode, User
from audit import actions
from audit.services import record
from core.models import IdempotencyRecord
from notifications.kinds import Kind
from notifications.models import Notification
from organisations import audit as organisation_audit
from organisations.models import (
    LandlordApplication,
    Membership,
    Organisation,
    Role,
    TenantRequest,
)
from organisations.services import MEMBERSHIPS, managers_of
from sync.events import record_change
from sync.models import ChangeEvent, RefusedChange
from tenancies import linking

logger = logging.getLogger(__name__)

GRACE_PERIOD = timedelta(days=30)


def organisations_needing_another_owner(user):
    """Organisations where `user` is the only owner while other people are members."""
    # Filtered by ID rather than by a join, so every member is counted, not just `user`.
    owned = Membership.objects.filter(user=user, role=Role.OWNER).values("organisation_id")
    return (
        Organisation.objects.filter(id__in=owned)
        .annotate(
            owners=Count("memberships", filter=Q(memberships__role=Role.OWNER)),
            members=Count("memberships"),
        )
        .filter(owners=1, members__gt=1)
    )


@transaction.atomic
def request_deletion(request):
    user = User.objects.select_for_update().get(pk=request.user.pk)
    blocking = list(organisations_needing_another_owner(user).values_list("name", flat=True))
    if blocking:
        raise ValidationError(
            {
                "organisations": _("Give the owner role to someone else first in: %(names)s.")
                % {"names": ", ".join(blocking)}
            },
            code="transfer_ownership_first",
        )
    user.deletion_requested_at = timezone.now()
    user.save(update_fields=["deletion_requested_at", "updated_at"])
    record(actions.ACCOUNT_DELETION_REQUESTED, target=user, request=request)
    # Signed out everywhere at once; signing in again within the grace period cancels.
    user.auth_token_set.all().delete()
    return user


def due_for_deletion(now=None):
    now = now or timezone.now()
    return User.objects.filter(
        deleted_at__isnull=True, deletion_requested_at__lte=now - GRACE_PERIOD
    )


@transaction.atomic
def complete_deletion(user):
    """Erase the account's personal details. Returns False (and changes nothing) if the
    person became the only owner of an organisation with other members meanwhile."""
    user = User.objects.select_for_update().get(pk=user.pk)
    if organisations_needing_another_owner(user).exists():
        logger.warning("Account %s not deleted: it is the only owner of an organisation", user.pk)
        return False
    now = timezone.now()
    for membership in user.memberships.select_related("organisation"):
        _leave(membership, now)
    LandlordApplication.objects.filter(user=user, status=LandlordApplication.Status.PENDING).update(
        status=LandlordApplication.Status.WITHDRAWN, updated_at=now
    )
    TenantRequest.objects.filter(
        user=user, status__in=(TenantRequest.Status.PENDING, TenantRequest.Status.ACCEPTED)
    ).update(status=TenantRequest.Status.WITHDRAWN, updated_at=now)
    # Landlords keep their own tenant records (leases and money stay), without the account.
    linking.unlink_account(user)
    # Stored responses and codes may hold personal details.
    IdempotencyRecord.objects.filter(user=user).delete()
    SignInCode.objects.filter(user=user).delete()
    user.auth_token_set.all().delete()
    # Their inbox, what they typed in refused offline changes, and the requests to join that
    # carry their name in landlords' inboxes.
    user.notifications.all().delete()
    RefusedChange.objects.filter(author=user).delete()
    Notification.objects.filter(
        kind=Kind.JOIN_REQUEST_RECEIVED,
        target_id__in=[str(pk) for pk in user.tenant_requests.values_list("pk", flat=True)],
    ).delete()

    user.phone = None
    user.email = None
    user.full_name = ""
    user.set_unusable_password()
    user.is_active = False
    user.deleted_at = now
    user.save()
    record(actions.ACCOUNT_DELETED, target=user)
    return True


def _leave(membership, now):
    organisation = membership.organisation
    others = Membership.objects.filter(organisation=organisation).exclude(pk=membership.pk)
    alone = not others.exists()
    organisation_audit.membership_deleted(None, membership)
    if not alone:
        record_change(
            None,
            MEMBERSHIPS,
            membership.pk,
            ChangeEvent.Kind.DELETED,
            organisation_id=organisation.pk,
            fields=["role", "user"],
            recipient_ids=managers_of(organisation.pk),
        )
    membership.delete()
    if alone:
        organisation.closed_at = now
        organisation.save(update_fields=["closed_at", "updated_at"])
        record(actions.ORGANISATION_CLOSED, target=organisation, organisation=organisation)
