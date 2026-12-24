"""The request being answered, so an error logged while answering it is recorded with its
endpoint and the person signed in."""

import contextvars

from django.utils.functional import SimpleLazyObject, empty

from monitoring.timings import readable_route

current_request = contextvars.ContextVar("current_request", default=None)


def route_of(request):
    """The address pattern the request matched, readable: "/api/v1/buildings/<pk>"."""
    match = getattr(request, "resolver_match", None)
    return readable_route(match.route) if match is not None else request.path


def endpoint_of(request):
    return f"{request.method} {route_of(request)}" if request is not None else ""


def user_id_of(request):
    """The signed-in person's ID if the request already knows who it is. Never looks it up:
    the database may be unusable when an error is being recorded."""
    user = getattr(request, "user", None)
    if isinstance(user, SimpleLazyObject) and user._wrapped is empty:
        return None
    if user is None or not user.is_authenticated:
        return None
    return user.pk
