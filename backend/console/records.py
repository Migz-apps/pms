"""What the support pages show about one person, building or lease: read only, contacts mostly
hidden; money records come with what the platform team may undo."""

from accounts.models import User
from console import versions
from console.search import building_summary, lease_summary, organisation_of, person_summary
from organisations.roles import MANAGING_ROLES
from properties.models import Building
from tenancies.models import Lease

RECENT_EXPENSES = 20


def person(user_id):
    user = User.objects.select_related("platform_member").get(pk=user_id)
    devices = user.auth_token_set.order_by("-created")
    return {
        **person_summary(user),
        "last_signed_in_at": user.last_login,
        "preferred_language": user.preferred_language,
        "deletion_requested_at": user.deletion_requested_at,
        "landlord_applications": [
            {
                "id": str(application.pk),
                "organisation_name": application.organisation_name,
                "status": application.status,
                "created_at": application.created_at,
            }
            for application in user.landlord_applications.order_by("-created_at")
        ],
        "memberships": [
            {
                "organisation": organisation_of(membership),
                "role": membership.role,
                "job_title": membership.job_title,
            }
            for membership in user.memberships.select_related("organisation")
        ],
        "tenancies": [
            {
                "organisation": organisation_of(tenant),
                "tenant_record": str(tenant.pk),
                "archived": tenant.archived_at is not None,
            }
            for tenant in user.tenancies.select_related("organisation")
        ],
        "devices": [
            {
                "name": device.device_name,
                "signed_in_at": device.created,
                "last_used_at": device.expiry - versions.TOKEN_LIFETIME,
                "app_platform": device.app_platform,
                "app_version": device.app_version,
                "app_build": device.app_build,
                "notifications_on": device.notifications_on,
            }
            for device in devices
        ],
    }


def building(building_id):
    found = Building.objects.select_related("organisation").get(pk=building_id)
    units = found.units.filter(archived_at__isnull=True)
    managers = found.organisation.memberships.filter(role__in=MANAGING_ROLES).select_related("user")
    expenses = (
        found.expenses.filter(reverses__isnull=True)
        .select_related("reversal", "unit")
        .order_by("-paid_on", "-created_at")[:RECENT_EXPENSES]
    )
    return {
        **building_summary(found),
        "landmark": found.landmark,
        "created_at": found.created_at,
        "units": units.count(),
        # A lease that has not ended; units without any lease are not let.
        "units_let": units.filter(leases__isnull=False, leases__ended_on__isnull=True)
        .distinct()
        .count(),
        "managers": [
            {"id": str(m.user_id), "full_name": m.user.full_name, "role": m.role} for m in managers
        ],
        "expenses": [
            {
                "id": str(expense.pk),
                "category": expense.category,
                "amount": expense.amount.as_api(),
                "paid_on": expense.paid_on,
                "unit": expense.unit.name if expense.unit else None,
                # A reversal is itself an expense, dated the day it was made.
                "reversal": (
                    {"reason": expense.reversal.reason, "reversed_on": expense.reversal.paid_on}
                    if hasattr(expense, "reversal")
                    else None
                ),
            }
            for expense in expenses
        ],
    }


def lease(lease_id):
    found = Lease.objects.select_related("tenant", "unit__building", "organisation").get(
        pk=lease_id
    )
    entries = (
        found.deposit_entries.filter(reverses__isnull=True)
        .select_related("reversal")
        .order_by("entry_date", "created_at")
    )
    return {
        **lease_summary(found),
        "organisation": organisation_of(found),
        "rent": found.rent.as_api(),
        "rent_period_months": found.rent_period_months,
        "end_date": found.end_date,
        "deposit_entries": [
            {
                "id": str(entry.pk),
                "kind": entry.kind,
                "amount": entry.amount.as_api(),
                "entry_date": entry.entry_date,
                "reason": entry.reason,
                "reversal": (
                    {"reason": entry.reversal.reason, "reversed_on": entry.reversal.entry_date}
                    if hasattr(entry, "reversal")
                    else None
                ),
            }
            for entry in entries
        ],
    }
