"""Who reaches the console's API: platform team members signed in through the console's two
steps, in a browser session (a cookie the page's code cannot read, with a CSRF token).

The session ends after 30 minutes without use (SESSION_COOKIE_AGE, renewed on each request)
and 12 hours after signing in, whatever happens (CONSOLE_SESSION_MAX_AGE). Phone tokens are
never accepted here.
"""

from django.conf import settings
from django.utils import timezone
from rest_framework.authentication import SessionAuthentication
from rest_framework.generics import GenericAPIView
from rest_framework.permissions import BasePermission
from rest_framework.views import APIView

from console.models import PlatformMember
from console.roles import PlatformPermission, role_can

# Set at the end of the console's sign-in: when the session started (a timestamp).
SIGNED_IN_AT = "console_signed_in_at"


def session_expired(session):
    """Whether the session is older than CONSOLE_SESSION_MAX_AGE. A session that does not
    say when it started is not a console session."""
    started = session.get(SIGNED_IN_AT)
    if started is None:
        return True
    age = timezone.now().timestamp() - started
    return age > settings.CONSOLE_SESSION_MAX_AGE.total_seconds()


def member_of(user):
    try:
        return user.platform_member
    except PlatformMember.DoesNotExist:
        return None


class ConsoleSessionAuthentication(SessionAuthentication):
    def authenticate(self, request):
        django_request = request._request
        user = getattr(django_request, "user", None)
        if user is None or not user.is_active:
            return None
        if session_expired(django_request.session):
            django_request.session.flush()
            return None
        if member_of(user) is None:
            return None
        self.enforce_csrf(request)
        return (user, None)

    def authenticate_header(self, request):
        # Makes refusals 401 (signed out) rather than 403, so the console asks to sign in.
        return "Session"


class IsPlatformStaff(BasePermission):
    def has_permission(self, request, view):
        member = member_of(request.user) if request.user.is_authenticated else None
        permission = getattr(view, "platform_permission", PlatformPermission.VIEW)
        return member is not None and role_can(member.role, permission)


class IsFoundingOwner(BasePermission):
    message = "Only the founding owner manages the platform team."

    def has_permission(self, request, view):
        member = member_of(request.user) if request.user.is_authenticated else None
        return member is not None and member.is_founding_owner


class ConsoleView(APIView):
    """A console page's API. Set `platform_permission` when it needs more than VIEW."""

    authentication_classes = (ConsoleSessionAuthentication,)
    permission_classes = (IsPlatformStaff,)
    platform_permission = PlatformPermission.VIEW


class ConsoleListView(ConsoleView, GenericAPIView):
    """A console list, newest first in pages (the API's usual cursor pages)."""

    def page_of(self, queryset, item):
        """The page of `queryset`, each record turned into data by `item`."""
        page = self.paginate_queryset(queryset)
        return self.get_paginated_response([item(record) for record in page])
