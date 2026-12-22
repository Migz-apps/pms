"""The base of every sync handler. Kept apart from the list of handlers (sync.handlers) so
handlers living in other apps can use it without a circular import."""

import uuid

from django.core.exceptions import ObjectDoesNotExist
from django.core.exceptions import ValidationError as DjangoValidationError
from django.utils.translation import gettext_lazy as _
from rest_framework.exceptions import NotFound, PermissionDenied, ValidationError

from organisations.models import Membership


def not_offline():
    return PermissionDenied(_("This change cannot be made offline."), code="not_supported_offline")


def organisation_id_from(value):
    try:
        return uuid.UUID(str(value))
    except ValueError:
        raise ValidationError(
            {"organisation": _("Send the ID of the organisation.")}, code="invalid"
        ) from None


class Handler:
    entity = ""
    serializer_class = None
    # Public reference data, also sent to signed-out phones.
    public = False
    creatable = frozenset()
    editable = frozenset()
    server_wins = frozenset()
    # Fields holding the ID of another synced record. A record created offline is named by
    # its temporary ID until the server creates it, so push swaps in the real one.
    references = frozenset()
    # Money records keep the phone's temporary ID as values["client_id"] on create, so the
    # same record is never created twice, even after the change IDs have expired.
    keeps_client_id = False

    def queryset(self, user, organisation_ids):
        raise NotImplementedError

    def snapshot_filter(self, organisation_ids):
        """Rows to send in full when the user just joined these organisations."""
        return None

    def representation(self, instance, request):
        return self.serializer_class(instance, context={"request": request}).data

    def get(self, request, record_id):
        organisation_ids = Membership.objects.filter(user=request.user).values("organisation_id")
        try:
            return self.queryset(request.user, organisation_ids).get(pk=record_id)
        except (ObjectDoesNotExist, DjangoValidationError, ValueError):
            # Unknown, malformed or someone else's: the same answer, revealing nothing.
            raise NotFound(code="record_not_found") from None

    def check_fields(self, names, allowed):
        unknown = sorted(set(names) - allowed)
        if unknown:
            raise ValidationError(
                dict.fromkeys(unknown, _("This field cannot be changed offline.")),
                code="field_not_syncable",
            )

    def create(self, request, values, organisation_id):
        raise not_offline()

    def update(self, request, instance, values):
        raise not_offline()

    def delete(self, request, instance):
        raise not_offline()

    def refused(self, request, mutation):
        """Called once a change was refused and nothing of it kept. The phone then shows the
        server's version; record types whose authors must also be told tell them here."""
