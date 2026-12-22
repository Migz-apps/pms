"""Tenant, lease and deposit changes, shared by the API views and offline sync so both apply
the same rules, audit log and change events. Each runs in one transaction."""

from django.core.files.storage import default_storage
from django.db import transaction
from django.utils import timezone
from django.utils.translation import gettext_lazy as _
from rest_framework.exceptions import PermissionDenied, ValidationError

from audit import actions
from billing import issuing
from organisations.permissions import MANAGERS_ONLY
from organisations.roles import Permission
from organisations.services import managers_of
from sync.events import record_change
from sync.models import ChangeEvent
from tenancies import audit
from tenancies.models import DepositEntry, Lease, LeaseDocument, Tenant

# Sync entity names, as phones know them.
ENTITIES = {
    Tenant: "tenants",
    Lease: "leases",
    DepositEntry: "deposit_entries",
    LeaseDocument: "lease_documents",
}

# The terms a tenant confirms: changing one asks them to confirm again.
KEY_TERMS = (
    "start_date",
    "end_date",
    "rent",
    "rent_period_months",
    "due_day",
    "deposit",
    "notice_days",
    "late_fee_kind",
    "late_fee_amount",
    "late_fee_percent",
    "late_fee_grace_days",
)


def require_tenant_manager(actor):
    if not actor.can(Permission.MANAGE_TENANTS):
        raise PermissionDenied(MANAGERS_ONLY, code="role_not_allowed")


@transaction.atomic
def create(request, actor, serializer, **extra):
    require_tenant_manager(actor)
    if serializer.Meta.model is Lease:
        extra.setdefault("billing_starts_on", issuing.billing_start_for(serializer.validated_data))
    instance = serializer.save(organisation=actor.organisation, **extra)
    audit.created(request, instance)
    notify(request, instance, ChangeEvent.Kind.CREATED, audit.snapshot(instance))
    if isinstance(instance, Lease):
        _touch_tenant(instance.tenant_id)
        issuing.lease_saved(request, instance)
    return instance


@transaction.atomic
def update(request, actor, serializer):
    require_tenant_manager(actor)
    before = audit.snapshot(serializer.instance)
    instance = serializer.save()
    if isinstance(instance, Lease) and instance.acknowledged_at is not None:
        after = audit.snapshot(instance)
        if any(before[term] != after[term] for term in KEY_TERMS):
            instance.acknowledged_at = None
            instance.acknowledged_by = None
            instance.save(update_fields=["acknowledged_at", "acknowledged_by", "updated_at"])
    changes = audit.updated(request, instance, before)
    if changes:
        notify(request, instance, ChangeEvent.Kind.UPDATED, changes)
        if isinstance(instance, Lease) and "ended_on" in changes:
            _touch_tenant(instance.tenant_id)
    if isinstance(instance, Lease):
        issuing.lease_saved(request, instance, changes)
    return instance


@transaction.atomic
def delete(request, actor, instance):
    """Allowed while nothing depends on the record; afterwards it can only be archived
    (tenants) or ended (leases), so its history stays."""
    require_tenant_manager(actor)
    _check_can_delete(instance)
    tenant_id = instance.tenant_id if isinstance(instance, Lease) else None
    files = _files_of(instance)
    audit.deleted(request, instance)
    notify(request, instance, ChangeEvent.Kind.DELETED, audit.snapshot(instance))
    instance.delete()
    transaction.on_commit(lambda: remove_files(files))
    if tenant_id is not None:
        _touch_tenant(tenant_id)


def _files_of(instance):
    """Stored files that go with a record: a document's, or a lease's documents'."""
    if isinstance(instance, LeaseDocument):
        return [instance.file.name]
    if isinstance(instance, Lease):
        return [document.file.name for document in instance.documents.all()]
    return []


def remove_files(names):
    for name in names:
        default_storage.delete(name)


@transaction.atomic
def acknowledge(request, lease):
    """The tenant confirms the lease as it stands: its terms and documents."""
    lease = Lease.objects.select_for_update().get(pk=lease.pk)
    if lease.ended_on is not None:
        raise ValidationError({"lease": _("This lease has ended.")}, code="lease_ended")
    if lease.acknowledged_at is None:
        lease.acknowledged_at = timezone.now()
        lease.acknowledged_by = request.user
        lease.save(update_fields=["acknowledged_at", "acknowledged_by", "updated_at"])
        audit.event(actions.LEASE_ACKNOWLEDGED, request, lease)
        notify(request, lease, ChangeEvent.Kind.UPDATED, ["acknowledged"])
    return lease


def _check_can_delete(instance):
    if isinstance(instance, Tenant) and instance.leases.exists():
        raise ValidationError(
            {"tenant": _("This tenant has a lease. Archive them instead.")},
            code="has_history",
        )
    if isinstance(instance, Lease) and (
        instance.acknowledged_at is not None or instance.deposit_entries.exists()
    ):
        raise ValidationError(
            {"lease": _("This lease was confirmed or has deposit records. End it instead.")},
            code="has_history",
        )
    if isinstance(instance, Lease) and (instance.invoices.exists() or instance.payments.exists()):
        raise ValidationError(
            {"lease": _("This lease has invoices or payments. End it instead.")},
            code="has_history",
        )
    if isinstance(instance, Lease) and instance.repairs.exists():
        raise ValidationError(
            {"lease": _("This lease has repairs. End it instead.")}, code="has_history"
        )
    if isinstance(instance, DepositEntry):
        raise ValidationError(
            {"deposit_entry": _("Deposit records cannot be removed. Add a correction.")},
            code="append_only",
        )


def _touch_tenant(tenant_id):
    """A tenant's current unit comes from their leases: stamping the tenant row sends the
    change to phones that receive tenants but not leases (staff)."""
    Tenant.objects.filter(pk=tenant_id).update(updated_at=timezone.now())


def involved(instance):
    """Who hears about a change: the organisation's owners and managers and, for a lease
    and its money, the tenant when they have an account."""
    recipients = managers_of(instance.organisation_id)
    lease = (
        instance
        if isinstance(instance, Lease)
        else getattr(instance, "lease", None)
        if isinstance(instance, DepositEntry | LeaseDocument)
        else None
    )
    if lease is not None and lease.tenant.user_id is not None:
        recipients.append(lease.tenant.user_id)
    return recipients


def notify(request, instance, kind, fields):
    record_change(
        request,
        ENTITIES[type(instance)],
        instance.pk,
        kind,
        organisation_id=instance.organisation_id,
        fields=fields,
        recipient_ids=involved(instance),
        record=instance,
    )
