"""Who may do what in an organisation: one table for every role, read by every check.

Tenants are not members of the organisation: they reach only their own leases, through the
tenant pages (tenancies.tenant_views), until their full view arrives in step 9.
"""

from django.db import models


class Role(models.TextChoices):
    OWNER = "owner", "Owner"
    MANAGER = "manager", "Manager"
    STAFF = "staff", "Staff"


class JobTitle(models.TextChoices):
    """What a staff member does, shown on the team list. Every title has the staff role's
    permissions."""

    CARETAKER = "caretaker", "Caretaker"
    SECURITY = "security", "Security"
    CLEANER = "cleaner", "Cleaner"
    ACCOUNTANT = "accountant", "Accountant"
    OTHER = "other", "Other"


class Permission(models.TextChoices):
    VIEW_ORGANISATION = "view_organisation"
    MANAGE_ORGANISATION = "manage_organisation"
    MANAGE_MEMBERS = "manage_members"
    GIVE_OWNER_ROLE = "give_owner_role"
    DECIDE_TENANT_REQUESTS = "decide_tenant_requests"
    MANAGE_PROPERTIES = "manage_properties"
    MANAGE_TENANTS = "manage_tenants"
    # Lease terms, deposits and lease documents: money and contracts, not for staff.
    VIEW_LEASES = "view_leases"
    # Recording by hand what tenants paid, and charges beyond the rent: owners and managers.
    RECORD_MONEY = "record_money"
    # Undoing a recorded money event: owners only, so whoever records money cannot also
    # quietly undo it.
    REVERSE_MONEY = "reverse_money"
    # Messages to the tenants of a building: owners and managers.
    SEND_ANNOUNCEMENTS = "send_announcements"
    # Every repair, to assign, change or cancel: owners and managers. Any member reports a
    # problem, and whoever a repair is assigned to works on it (maintenance.workflow).
    MANAGE_REPAIRS = "manage_repairs"
    # Giving, changing, reopening or cancelling tasks: owners and managers. Whoever a task is
    # given to marks it done (tasks.workflow).
    MANAGE_TASKS = "manage_tasks"


ROLE_PERMISSIONS = {
    Role.OWNER: frozenset(Permission),
    Role.MANAGER: frozenset(Permission) - {Permission.GIVE_OWNER_ROLE, Permission.REVERSE_MONEY},
    Role.STAFF: frozenset({Permission.VIEW_ORGANISATION}),
}


def role_can(role, permission):
    return permission in ROLE_PERMISSIONS.get(role, frozenset())


def roles_with(permission):
    return frozenset(role for role, granted in ROLE_PERMISSIONS.items() if permission in granted)


# Roles that run the organisation; they hear about every change in it.
MANAGING_ROLES = roles_with(Permission.MANAGE_ORGANISATION)
