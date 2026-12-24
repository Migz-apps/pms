from django.conf import settings
from django.contrib.admin import AdminSite
from django.shortcuts import redirect
from django.utils import timezone

from console.permissions import SIGNED_IN_AT


class ConsoleAdminSite(AdminSite):
    """The Django admin, kept for the founding owner as a fallback to the console. Its own
    password sign-in is switched off: people are sent to the console, whose two steps are
    then the only way to a session. Console sessions end after 12 hours here too."""

    def has_permission(self, request):
        return super().has_permission(request) and not _too_old(request.session)

    def login(self, request, extra_context=None):
        return redirect(settings.CONSOLE_URL)


def _too_old(session):
    started = session.get(SIGNED_IN_AT)
    if started is None:
        return False
    age = timezone.now().timestamp() - started
    return age > settings.CONSOLE_SESSION_MAX_AGE.total_seconds()
