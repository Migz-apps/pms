"""Linking a landlord's tenant record to the account of the person renting: when the
landlord accepts their request to join, or when they use an invitation code."""

from django.db import transaction
from django.utils.translation import gettext_lazy as _
from rest_framework.exceptions import ValidationError

from accounts.encryption import contact_fingerprint
from audit import actions
from sync.models import ChangeEvent
from tenancies import audit, services
from tenancies.models import Tenant


@transaction.atomic
def link(request, tenant, user):
    """Makes `user` the person behind `tenant`, which gives them the tenant pages."""
    tenant = Tenant.objects.select_for_update().get(pk=tenant.pk)
    if tenant.user_id == user.pk:
        return tenant
    if tenant.user_id is not None:
        raise ValidationError(
            {"tenant": _("This tenant record is already used by someone else.")},
            code="already_linked",
        )
    if Tenant.objects.filter(organisation=tenant.organisation_id, user=user).exists():
        raise ValidationError(
            {"tenant": _("This person is already one of your tenants.")},
            code="already_tenant",
        )
    tenant.user = user
    tenant.save(update_fields=["user", "updated_at"])
    audit.event(actions.TENANT_LINKED, request, tenant, {"user": [None, str(user.pk)]})
    services.notify(request, tenant, ChangeEvent.Kind.UPDATED, ["user"])
    return tenant


def link_accepted_request(request, actor, tenant_request, tenant_id=None):
    """After a request to join was accepted: link the record the landlord chose, or create
    one from the person's details."""
    services.require_tenant_manager(actor)
    if tenant_id is not None:
        tenant = Tenant.objects.filter(organisation=actor.organisation, pk=tenant_id).first()
        if tenant is None:
            # The code for a linked record the server does not have, such as one made
            # offline and not sent yet; the app asks to wait for sync.
            raise ValidationError(
                {"tenant": _("This tenant was not found.")}, code="does_not_exist"
            )
        return link(request, tenant, tenant_request.user)
    existing = Tenant.objects.filter(
        organisation=actor.organisation, user=tenant_request.user
    ).first()
    if existing is not None:
        return existing
    user = tenant_request.user
    tenant = Tenant(
        organisation=actor.organisation,
        full_name=user.full_name,
        phone=user.phone,
        email=user.email,
    )
    if _contact_taken(tenant):
        raise ValidationError(
            {
                "tenant": _(
                    "A tenant record already has this person's phone number or email. "
                    "Link that record instead."
                )
            },
            code="contact_taken",
        )
    tenant.save()
    audit.created(request, tenant)
    services.notify(request, tenant, ChangeEvent.Kind.CREATED, audit.snapshot(tenant))
    return link(request, tenant, user)


def _contact_taken(tenant):
    return any(
        value
        and Tenant.objects.filter(
            organisation=tenant.organisation,
            **{f"{field}_fingerprint": contact_fingerprint(field, value)},
        ).exists()
        for field, value in (("phone", tenant.phone), ("email", tenant.email))
    )


@transaction.atomic
def unlink_account(user):
    """The account is being erased: the landlords keep their own records of the person,
    without the link to the account."""
    for tenant in Tenant.objects.select_for_update().filter(user=user):
        tenant.user = None
        tenant.save(update_fields=["user", "updated_at"])
        audit.event(actions.TENANT_UNLINKED, None, tenant, {"user": [str(user.pk), None]})
