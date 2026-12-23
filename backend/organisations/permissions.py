from django.utils.translation import gettext_lazy as _
from rest_framework.permissions import SAFE_METHODS, BasePermission

from organisations.scoping import get_active_membership

MANAGERS_ONLY = _("Only owners and managers can do this.")


class CanManageOrganisationForWrites(BasePermission):
    """Every member can read; only owners and managers can change things."""

    message = MANAGERS_ONLY
    code = "role_not_allowed"

    def has_permission(self, request, view):
        if request.method in SAFE_METHODS:
            return True
        return get_active_membership(request).can_manage


class CanManageOrganisation(BasePermission):
    """Only owners and managers, also for reading (contacts of people not yet members)."""

    message = MANAGERS_ONLY
    code = "role_not_allowed"

    def has_permission(self, request, view):
        return get_active_membership(request).can_manage
