"""Small rules shared by the serializers and services."""

from core.money import Money
from tenancies.models import DepositEntry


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
