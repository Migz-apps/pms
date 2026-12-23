"""Offline changes to tenants, leases and deposit entries, and the list of lease documents
(uploaded online only). Registered in sync.handlers.

Staff receive tenants with their name, phone and unit only, and no leases, deposits or
documents: money and contracts stay with owners and managers.
"""

from django.db.models import OuterRef, Q, Subquery

from organisations.buildings import assigned_to, in_my_buildings
from organisations.models import Membership
from organisations.roles import Permission, role_can, roles_with
from organisations.scoping import find_membership
from properties.models import Unit
from sync.handler_base import Handler, organisation_id_from
from tenancies import deposits, services
from tenancies.deposit_serializers import DepositEntrySerializer
from tenancies.models import DepositEntry, Lease, LeaseDocument, Tenant
from tenancies.rules import with_current_unit
from tenancies.serializers import (
    LeaseSerializer,
    StaffTenantSerializer,
    TenantSerializer,
)
from tenancies.tenant_serializers import LeaseDocumentSerializer

LEASE_TERMS = frozenset(
    {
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
    }
)


def lease_viewers(user, organisation_ids):
    """The organisations among `organisation_ids` where `user` may see leases."""
    return Membership.objects.filter(
        user=user,
        organisation_id__in=organisation_ids,
        role__in=roles_with(Permission.VIEW_LEASES),
    ).values("organisation_id")


class TenancyHandler(Handler):
    """Records changed offline through the same services as the API."""

    model = None

    def queryset(self, user, organisation_ids):
        return self.model.objects.filter(organisation_id__in=lease_viewers(user, organisation_ids))

    def _serializer(self, request, organisation, **kwargs):
        return self.serializer_class(
            context={"request": request, "organisation": organisation}, **kwargs
        )

    def create(self, request, values, organisation_id):
        actor = find_membership(request.user, organisation_id_from(organisation_id))
        serializer = self._serializer(request, actor.organisation, data=values)
        serializer.is_valid(raise_exception=True)
        return services.create(request, actor, serializer)

    def update(self, request, instance, values):
        actor = find_membership(request.user, instance.organisation_id)
        serializer = self._serializer(
            request, actor.organisation, instance=instance, data=values, partial=True
        )
        serializer.is_valid(raise_exception=True)
        return services.update(request, actor, serializer)

    def delete(self, request, instance):
        actor = find_membership(request.user, instance.organisation_id)
        services.delete(request, actor, instance)


class TenantHandler(TenancyHandler):
    entity = "tenants"
    model = Tenant
    serializer_class = TenantSerializer
    creatable = frozenset({"full_name", "phone", "email", "notes"})
    editable = creatable | {"archived"}
    server_wins = frozenset({"archived"})

    def queryset(self, user, organisation_ids):
        # Every member receives tenants; each row knows the reader's role, so staff get less,
        # and only the tenants living in the buildings they work in.
        my_role = Membership.objects.filter(organisation=OuterRef("organisation_id"), user=user)
        their_units = Unit.objects.filter(building__in=assigned_to(user)).values("pk")
        return with_current_unit(
            Tenant.objects.filter(organisation_id__in=organisation_ids).annotate(
                reader_role=Subquery(my_role.values("role")[:1])
            )
        ).filter(in_my_buildings(user, organisation_ids) | Q(current_unit_id__in=their_units))

    def representation(self, instance, request):
        full = role_can(getattr(instance, "reader_role", None), Permission.VIEW_LEASES)
        serializer = TenantSerializer if full else StaffTenantSerializer
        return serializer(instance, context={"request": request}).data


class LeaseHandler(TenancyHandler):
    entity = "leases"
    model = Lease
    serializer_class = LeaseSerializer
    creatable = LEASE_TERMS | {"unit", "tenant"}
    editable = LEASE_TERMS | {"ended_on"}
    # Money, and ending a lease, apply only to the state the phone saw.
    server_wins = frozenset({"rent", "deposit", "ended_on", "late_fee_amount", "late_fee_percent"})
    references = frozenset({"unit", "tenant"})


class DepositEntryHandler(TenancyHandler):
    """Created offline, never changed: a mistake is undone by a reversal, itself a new
    entry (possibly naming an entry not sent yet)."""

    entity = "deposit_entries"
    model = DepositEntry
    serializer_class = DepositEntrySerializer
    creatable = frozenset({"lease", "kind", "amount", "entry_date", "reason", "reverses"})
    references = frozenset({"lease", "reverses"})
    keeps_client_id = True

    def create(self, request, values, organisation_id):
        client_id = values.pop("client_id", None)
        actor = find_membership(request.user, organisation_id_from(organisation_id))
        services.require_tenant_manager(actor)
        if client_id is not None:
            # Sent again, even long after: the entry already recorded, never a second one.
            existing = DepositEntry.objects.filter(
                organisation=actor.organisation, client_id=client_id
            ).first()
            if existing is not None:
                return existing
        serializer = self._serializer(request, actor.organisation, data=values)
        serializer.is_valid(raise_exception=True)
        return deposits.record(request, actor, serializer, client_id=client_id)

    def delete(self, request, instance):
        Handler.delete(self, request, instance)


class LeaseDocumentHandler(TenancyHandler):
    """Read only: documents are uploaded and removed online."""

    entity = "lease_documents"
    model = LeaseDocument
    serializer_class = LeaseDocumentSerializer

    def create(self, request, values, organisation_id):
        return Handler.create(self, request, values, organisation_id)

    def update(self, request, instance, values):
        return Handler.update(self, request, instance, values)

    def delete(self, request, instance):
        Handler.delete(self, request, instance)
