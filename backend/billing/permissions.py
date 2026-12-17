"""Who may see and record billing: owners and managers. Staff see none of it."""

from rest_framework.exceptions import PermissionDenied
from rest_framework.permissions import SAFE_METHODS, BasePermission

from organisations.permissions import MANAGERS_ONLY
from organisations.roles import Permission
from organisations.scoping import get_active_membership


def require_recorder(actor):
    if not actor.can(Permission.RECORD_MONEY):
        raise PermissionDenied(MANAGERS_ONLY, code="role_not_allowed")


class CanSeeBilling(BasePermission):
    """Reading needs the right to see leases; writing, the right to record money."""

    message = MANAGERS_ONLY
    code = "role_not_allowed"

    def has_permission(self, request, view):
        membership = get_active_membership(request)
        if not membership.can(Permission.VIEW_LEASES):
            return False
        return request.method in SAFE_METHODS or membership.can(Permission.RECORD_MONEY)
