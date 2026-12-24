"""What each platform role may do in the console: one table, read by every check. Managing the
team is the founding owner's alone (console.permissions.IsFoundingOwner)."""

from django.db import models

from console.models import PlatformRole


class PlatformPermission(models.TextChoices):
    # Every page: figures, errors, performance, failures, search, the audit log.
    VIEW = "view"
    APPROVE_LANDLORDS = "approve_landlords"
    RESOLVE_ERRORS = "resolve_errors"
    # Showing a person's full phone number or email (audited each time).
    SHOW_CONTACTS = "show_contacts"
    # Undoing money records after the owner's 7 days: owners only.
    REVERSE_MONEY = "reverse_money"
    # What the author of a refused offline change had typed: owners only.
    SEE_REFUSED_VALUES = "see_refused_values"
    SET_MINIMUM_VERSION = "set_minimum_version"


ROLE_PERMISSIONS = {
    PlatformRole.OWNER: frozenset(PlatformPermission),
    PlatformRole.SUPPORT: frozenset(
        {
            PlatformPermission.VIEW,
            PlatformPermission.APPROVE_LANDLORDS,
            PlatformPermission.RESOLVE_ERRORS,
            PlatformPermission.SHOW_CONTACTS,
        }
    ),
}


def role_can(role, permission):
    return permission in ROLE_PERMISSIONS.get(role, frozenset())
