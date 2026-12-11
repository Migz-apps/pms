"""Who may do what in an organisation: one table for every role, read by every check.

Tenants are not members of the organisation: until their own pages arrive (steps 6 and 9)
they can only see and withdraw their own requests to join.
"""

from django.db import models


class Role(models.TextChoices):
    OWNER = "owner", "Owner"
    MANAGER = "manager", "Manager"
    STAFF = "staff", "Staff"


class Permission(models.TextChoices):
    VIEW_ORGANISATION = "view_organisation"
    MANAGE_ORGANISATION = "manage_organisation"
    MANAGE_MEMBERS = "manage_members"
    GIVE_OWNER_ROLE = "give_owner_role"
    DECIDE_TENANT_REQUESTS = "decide_tenant_requests"
    MANAGE_PROPERTIES = "manage_properties"


ROLE_PERMISSIONS = {
    Role.OWNER: frozenset(Permission),
    Role.MANAGER: frozenset(Permission) - {Permission.GIVE_OWNER_ROLE},
    Role.STAFF: frozenset({Permission.VIEW_ORGANISATION}),
}


def role_can(role, permission):
    return permission in ROLE_PERMISSIONS.get(role, frozenset())


def roles_with(permission):
    return frozenset(role for role, granted in ROLE_PERMISSIONS.items() if permission in granted)


# Roles that run the organisation; they hear about every change in it.
MANAGING_ROLES = roles_with(Permission.MANAGE_ORGANISATION)
