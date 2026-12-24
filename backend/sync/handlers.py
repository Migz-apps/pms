"""What sync can read and change for each kind of record. Changes go through the same
services as the API, so rules, permissions, audit and change events always apply."""

from django.db.models import OuterRef, Q, Subquery

from billing.sync_handlers import (
    InvoiceHandler,
    PaymentHandler,
    ReceiptHandler,
    ReversalHandler,
)
from countries.models import Country
from countries.serializers import CountrySerializer
from expenses.sync_handlers import ExpenseHandler, ExpensePhotoHandler
from maintenance.sync_handlers import RepairPhotoHandler, RepairRequestHandler, RepairUpdateHandler
from notifications.sync_handlers import NotificationHandler
from organisations import services
from organisations.buildings import every_building_of
from organisations.models import BuildingAssignment, Membership, Organisation
from organisations.scoping import find_membership
from organisations.serializers import (
    BuildingAssignmentSerializer,
    MembershipSerializer,
    OrganisationSerializer,
)
from properties.sync_handlers import (
    BuildingHandler,
    FloorHandler,
    PropertyPhotoHandler,
    UnitHandler,
)
from sync.handler_base import Handler
from tasks.sync_handlers import TaskHandler, TaskPhotoHandler, TaskUpdateHandler
from tenancies.sync_handlers import (
    DepositEntryHandler,
    LeaseDocumentHandler,
    LeaseHandler,
    TenantHandler,
)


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
        # With its country, which every organisation's representation names.
        return (
            Organisation.objects.filter(id__in=organisation_ids)
            .annotate(my_role=Subquery(my_role.values("role")[:1]))
            .select_related("country")
        )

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
    """People join by accepting an invitation (online), never by an offline change."""

    entity = "memberships"
    serializer_class = MembershipSerializer
    editable = frozenset({"role"})
    server_wins = frozenset({"role"})

    def queryset(self, user, organisation_ids):
        return Membership.objects.filter(organisation_id__in=organisation_ids).select_related(
            "user"
        )

    def update(self, request, instance, values):
        actor = find_membership(request.user, instance.organisation_id)
        serializer = MembershipSerializer(instance, data=values, partial=True)
        serializer.is_valid(raise_exception=True)
        return services.change_role(request, actor, serializer)

    def delete(self, request, instance):
        actor = find_membership(request.user, instance.organisation_id)
        services.remove_member(request, actor, instance)


class BuildingAssignmentHandler(Handler):
    """Read only, changed online: every assignment of an organisation for its owners and
    managers, their own for staff."""

    entity = "building_assignments"
    serializer_class = BuildingAssignmentSerializer

    def queryset(self, user, organisation_ids):
        return BuildingAssignment.objects.filter(organisation_id__in=organisation_ids).filter(
            Q(organisation_id__in=every_building_of(user, organisation_ids))
            | Q(membership__user=user)
        )


HANDLERS = {
    handler.entity: handler
    for handler in (
        CountryHandler(),
        OrganisationHandler(),
        MembershipHandler(),
        BuildingAssignmentHandler(),
        BuildingHandler(),
        FloorHandler(),
        UnitHandler(),
        PropertyPhotoHandler(),
        TenantHandler(),
        LeaseHandler(),
        DepositEntryHandler(),
        LeaseDocumentHandler(),
        InvoiceHandler(),
        PaymentHandler(),
        ReceiptHandler(),
        ReversalHandler(),
        RepairRequestHandler(),
        RepairUpdateHandler(),
        RepairPhotoHandler(),
        ExpenseHandler(),
        ExpensePhotoHandler(),
        TaskHandler(),
        TaskUpdateHandler(),
        TaskPhotoHandler(),
        NotificationHandler(),
    )
}
