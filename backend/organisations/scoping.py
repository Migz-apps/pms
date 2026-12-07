"""Limits every query to the organisation the caller is working in."""

import uuid

from django.utils.translation import gettext_lazy as _
from rest_framework.exceptions import NotFound, ValidationError

from organisations.models import Membership

ORGANISATION_HEADER = "X-Organisation-ID"


def get_active_membership(request):
    """The caller's membership in the organisation named by the X-Organisation-ID header.

    A missing or malformed header is a client error. An organisation the caller does not
    belong to answers "not found", so the API never reveals that it exists.
    """
    cached = getattr(request, "_active_membership", None)
    if cached is not None:
        return cached

    raw_id = request.headers.get(ORGANISATION_HEADER)
    if not raw_id:
        raise ValidationError(
            {
                ORGANISATION_HEADER: _("Send the %(header)s header.")
                % {"header": ORGANISATION_HEADER}
            },
            code="organisation_required",
        )
    try:
        organisation_id = uuid.UUID(raw_id)
    except ValueError:
        raise ValidationError(
            {ORGANISATION_HEADER: _("Not a valid organisation ID.")}, code="invalid"
        ) from None

    membership = find_membership(request.user, organisation_id)
    request._active_membership = membership
    return membership


def find_membership(user, organisation_id):
    """The user's membership in an organisation; "not found" if they do not belong to it."""
    membership = (
        Membership.objects.select_related("organisation")
        .filter(organisation_id=organisation_id, user=user)
        .first()
    )
    if membership is None:
        raise NotFound(code="organisation_not_found")
    return membership


class OrganisationScopedMixin:
    """For views of organisation-owned models: reads and writes stay inside the active
    organisation, and new records are created in it."""

    @property
    def active_membership(self):
        return get_active_membership(self.request)

    def initial(self, request, *args, **kwargs):
        super().initial(request, *args, **kwargs)
        # Resolve after authentication so a bad header fails before any work is done.
        get_active_membership(request)

    def get_queryset(self):
        return super().get_queryset().filter(organisation=self.active_membership.organisation)

    def perform_create(self, serializer):
        serializer.save(organisation=self.active_membership.organisation)
