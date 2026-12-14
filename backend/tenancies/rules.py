"""Small rules shared by the serializers and services."""

from django.db.models import OuterRef, Subquery

from core.money import Money
from tenancies.models import DepositEntry, Lease


def with_current_unit(tenants):
    """Tenants with the unit of their active lease, in the same query."""
    active = Lease.objects.filter(tenant=OuterRef("pk"), ended_on__isnull=True)
    return tenants.annotate(current_unit_id=Subquery(active.values("unit_id")[:1]))


def deposit_held(lease):
    """What is held for the lease now: received, less deductions and refunds."""
    held = Money.zero(lease.rent.currency)
    for entry in lease.deposit_entries.all():
        held = (
            held + entry.amount if entry.kind == DepositEntry.Kind.RECEIVED else held - entry.amount
        )
    return held


def has_active_lease(tenant):
    return tenant.leases.filter(ended_on__isnull=True).exists()
