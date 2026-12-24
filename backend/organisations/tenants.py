"""Tenant requests: someone renting a place asks a landlord to accept them as a tenant."""

from django.contrib.auth import get_user_model
from django.core.exceptions import ValidationError as DjangoValidationError
from django.db import transaction
from django.utils import timezone
from django.utils.translation import gettext_lazy as _
from rest_framework.exceptions import NotFound, PermissionDenied, ValidationError

from audit import actions
from audit.services import record
from console.rules import check_not_platform_account
from countries.phone import normalize_phone
from organisations.models import Membership, Organisation, TenantRequest
from organisations.permissions import MANAGERS_ONLY
from organisations.roles import MANAGING_ROLES, Permission
from organisations.services import managers_of
from sync.events import record_change
from sync.models import ChangeEvent

Status = TenantRequest.Status
TENANT_REQUESTS = "tenant_requests"
ALREADY_MEMBER = _("You already belong to this organisation.")


def landlord_organisations(identifier, caller):
    """Open organisations run (owner or manager) by the account with this phone or email,
    leaving out those `caller` already belongs to.

    Landlords are businesses and their names are shown to confirm the right one, so this
    reveals that the phone or email belongs to a landlord; ordinary accounts stay hidden.
    """
    landlord = _account_for(identifier)
    organisations = list(
        Organisation.objects.filter(
            closed_at__isnull=True,
            memberships__user=landlord,
            memberships__role__in=MANAGING_ROLES,
        ).order_by("name")
    )
    if landlord is None or not organisations:
        raise NotFound(
            _("No landlord uses this phone number or email yet. Ask them to join."),
            code="landlord_not_found",
        )
    mine = set(Membership.objects.filter(user=caller).values_list("organisation_id", flat=True))
    available = [organisation for organisation in organisations if organisation.pk not in mine]
    if not available:
        raise ValidationError(ALREADY_MEMBER, code="already_member")
    return available


def _account_for(identifier):
    """The account with this email or phone (typed in any common way), or None."""
    user_model = get_user_model()
    identifier = identifier.strip()
    try:
        if "@" not in identifier:
            identifier = normalize_phone(identifier)
        return user_model.objects.get_by_phone_or_email(identifier)
    except (DjangoValidationError, user_model.DoesNotExist):
        return None


@transaction.atomic
def send(request, organisation, message):
    user = request.user
    check_not_platform_account(user)
    if (
        organisation.closed_at
        or not Membership.objects.filter(
            organisation=organisation, role__in=MANAGING_ROLES
        ).exists()
    ):
        raise NotFound(code="landlord_not_found")
    if Membership.objects.filter(organisation=organisation, user=user).exists():
        raise ValidationError(ALREADY_MEMBER, code="already_member")
    active = (Status.PENDING, Status.ACCEPTED)
    if TenantRequest.objects.filter(
        user=user, organisation=organisation, status__in=active
    ).exists():
        raise ValidationError(_("You already asked this landlord."), code="tenant_request_exists")
    tenant_request = TenantRequest.objects.create(
        user=user, organisation=organisation, message=message
    )
    record(
        actions.TENANT_REQUEST_SENT,
        target=tenant_request,
        request=request,
        organisation=organisation,
    )
    _event(request, tenant_request, ChangeEvent.Kind.CREATED, ["message"])
    return tenant_request


@transaction.atomic
def decide(request, actor, tenant_request, accept):
    """`actor` is the deciding owner or manager's membership in the organisation."""
    if not actor.can(Permission.DECIDE_TENANT_REQUESTS):
        raise PermissionDenied(MANAGERS_ONLY, code="role_not_allowed")
    tenant_request = TenantRequest.objects.select_for_update().get(pk=tenant_request.pk)
    _check_pending(tenant_request)
    new_status = Status.ACCEPTED if accept else Status.DECLINED
    tenant_request.status = new_status
    tenant_request.decided_by = request.user
    tenant_request.decided_at = timezone.now()
    tenant_request.save()
    record(
        actions.TENANT_REQUEST_ACCEPTED if accept else actions.TENANT_REQUEST_DECLINED,
        target=tenant_request,
        request=request,
        organisation=tenant_request.organisation,
        changes={"status": [Status.PENDING, new_status]},
    )
    _event(request, tenant_request, ChangeEvent.Kind.UPDATED, ["status"])
    return tenant_request


@transaction.atomic
def withdraw(request, tenant_request):
    tenant_request = TenantRequest.objects.select_for_update().get(pk=tenant_request.pk)
    _check_pending(tenant_request)
    tenant_request.status = Status.WITHDRAWN
    tenant_request.save()
    record(
        actions.TENANT_REQUEST_WITHDRAWN,
        target=tenant_request,
        request=request,
        organisation=tenant_request.organisation,
    )
    return tenant_request


def _check_pending(tenant_request):
    if tenant_request.status != Status.PENDING:
        raise ValidationError(_("This request was already answered."), code="not_pending")


def _event(request, tenant_request, kind, fields):
    """Not synced to phones: recorded so the people involved are notified."""
    record_change(
        request,
        TENANT_REQUESTS,
        tenant_request.pk,
        kind,
        organisation_id=tenant_request.organisation_id,
        fields=fields,
        recipient_ids=[*managers_of(tenant_request.organisation_id), tenant_request.user_id],
        record=tenant_request,
    )
