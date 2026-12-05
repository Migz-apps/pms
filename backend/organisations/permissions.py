from rest_framework.permissions import SAFE_METHODS, BasePermission

from organisations.scoping import get_active_membership


class CanManageOrganisationForWrites(BasePermission):
    """Every member can read; only owners and managers can change things."""

    message = "Only owners and managers can do this."
    code = "role_not_allowed"

    def has_permission(self, request, view):
        if request.method in SAFE_METHODS:
            return True
        return get_active_membership(request).can_manage
