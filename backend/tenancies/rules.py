"""Small rules shared by the serializers and services."""

from django.db.models import OuterRef, Subquery

from tenancies.models import Lease


def with_current_unit(tenants):
    """Tenants with the unit of their active lease, in the same query."""
    active = Lease.objects.filter(tenant=OuterRef("pk"), ended_on__isnull=True)
    return tenants.annotate(current_unit_id=Subquery(active.values("unit_id")[:1]))


def has_active_lease(tenant):
    return tenant.leases.filter(ended_on__isnull=True).exists()
