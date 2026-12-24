"""Platform team accounts are kept apart from the organisations they look after: such an
account never applies as a landlord, joins an organisation or rents, and an account already
in an organisation, renting or applying cannot join the team."""

from django.utils.translation import gettext_lazy as _
from rest_framework.exceptions import PermissionDenied

from console.models import PlatformMember

PLATFORM_ACCOUNT = _(
    "Platform team accounts cannot be landlords, tenants or staff. "
    "Use another phone number or email."
)


def is_platform_account(user):
    return PlatformMember.objects.filter(user=user).exists()


def check_not_platform_account(user):
    if is_platform_account(user):
        raise PermissionDenied(PLATFORM_ACCOUNT, code="platform_account")


def has_other_roles(user):
    """Whether the account works in or rents from an organisation, or asked to."""
    return (
        user.memberships.exists()
        or user.tenancies.exists()
        or user.landlord_applications.exists()
        or user.tenant_requests.exists()
    )
