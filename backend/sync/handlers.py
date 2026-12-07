"""What sync can read and change for each kind of record. Changes go through the same
services as the API, so rules, permissions, audit and change events always apply."""

import uuid

from django.core.exceptions import ObjectDoesNotExist
from django.core.exceptions import ValidationError as DjangoValidationError
from django.db.models import OuterRef, Subquery
from django.utils.translation import gettext_lazy as _
from rest_framework.exceptions import NotFound, PermissionDenied, ValidationError

from countries.models import Country
from countries.serializers import CountrySerializer
from organisations import services
from organisations.models import Membership, Organisation
from organisations.scoping import find_membership
from organisations.serializers import (
    MembershipCreateSerializer,
    MembershipSerializer,
    OrganisationSerializer,
)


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


class CountryHandler(Handler):
    entity = "countries"
    serializer_class = CountrySerializer
    public = True

    def queryset(self, user, organisation_ids):
        return Country.objects.all()


class OrganisationHandler(Handler):
    entity = "organisations"
    serializer_class = OrganisationSerializer
    creatable = frozenset({"name", "country"})
    editable = frozenset({"name"})

    def queryset(self, user, organisation_ids):
        my_role = Membership.objects.filter(organisation=OuterRef("pk"), user=user)
        return Organisation.objects.filter(id__in=organisation_ids).annotate(
            my_role=Subquery(my_role.values("role")[:1])
        )

    def snapshot_filter(self, organisation_ids):
        return {"id__in": organisation_ids}

    def create(self, request, values, organisation_id):
        serializer = OrganisationSerializer(data=values, context={"request": request})
        serializer.is_valid(raise_exception=True)
        return services.create_organisation(request, serializer)

    def update(self, request, instance, values):
        actor = find_membership(request.user, instance.pk)
        serializer = OrganisationSerializer(instance, data=values, partial=True)
        serializer.is_valid(raise_exception=True)
        return services.update_organisation(request, actor, serializer)


class MembershipHandler(Handler):
    entity = "memberships"
    serializer_class = MembershipSerializer
    creatable = frozenset({"identifier", "role"})
    editable = frozenset({"role"})
    server_wins = frozenset({"role"})

    def queryset(self, user, organisation_ids):
        return Membership.objects.filter(organisation_id__in=organisation_ids).select_related(
            "user"
        )

    def snapshot_filter(self, organisation_ids):
        return {"organisation_id__in": organisation_ids}

    def create(self, request, values, organisation_id):
        actor = find_membership(request.user, organisation_id_from(organisation_id))
        serializer = MembershipCreateSerializer(
            data=values, context={"request": request, "organisation": actor.organisation}
        )
        serializer.is_valid(raise_exception=True)
        return services.add_member(request, actor, serializer)

    def update(self, request, instance, values):
        actor = find_membership(request.user, instance.organisation_id)
        serializer = MembershipSerializer(instance, data=values, partial=True)
        serializer.is_valid(raise_exception=True)
        return services.change_role(request, actor, serializer)

    def delete(self, request, instance):
        actor = find_membership(request.user, instance.organisation_id)
        services.remove_member(request, actor, instance)


HANDLERS = {
    handler.entity: handler
    for handler in (CountryHandler(), OrganisationHandler(), MembershipHandler())
}
