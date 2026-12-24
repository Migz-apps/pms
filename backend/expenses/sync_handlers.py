"""Expenses on phones, for owners and managers only (staff and tenants receive none). They
can be recorded and reversed offline and keep the phone's ID, so one sent again is never
made twice; receipt photos are added online only. Registered in sync.handlers."""

from billing.permissions import require_recorder
from billing.recording import already_recorded
from expenses import services
from expenses.models import Expense, ExpensePhoto
from expenses.serializers import (
    ExpensePhotoSerializer,
    ExpenseReversalSerializer,
    ExpenseSerializer,
)
from organisations.models import Membership
from organisations.roles import Permission, roles_with
from organisations.scoping import find_membership
from sync.handler_base import Handler, organisation_id_from


def _recorded_by(user, organisation_ids):
    """The organisations, of `organisation_ids`, where `user` records money."""
    return Membership.objects.filter(
        user=user,
        organisation_id__in=organisation_ids,
        role__in=roles_with(Permission.RECORD_MONEY),
    ).values("organisation_id")


class ExpenseHandler(Handler):
    entity = "expenses"
    serializer_class = ExpenseSerializer
    creatable = frozenset(
        {
            "repair",
            "building",
            "unit",
            "category",
            "amount",
            "paid_on",
            "method",
            "paid_to",
            "note",
            "reverses",
            "reason",
        }
    )
    references = frozenset({"repair", "building", "unit", "reverses"})
    keeps_client_id = True

    def queryset(self, user, organisation_ids):
        return Expense.objects.filter(organisation_id__in=_recorded_by(user, organisation_ids))

    def create(self, request, values, organisation_id):
        client_id = values.pop("client_id", None)
        actor = find_membership(request.user, organisation_id_from(organisation_id))
        require_recorder(actor)
        existing = already_recorded(Expense, actor.organisation_id, client_id)
        if existing is not None:
            # Sent again, even long after: the record already made, never a second one.
            return existing
        reversing = values.get("reverses") is not None
        serializer_class = ExpenseReversalSerializer if reversing else ExpenseSerializer
        serializer = serializer_class(
            data=values, context={"request": request, "organisation": actor.organisation}
        )
        serializer.is_valid(raise_exception=True)
        service = services.reverse if reversing else services.record
        return service(request, actor, serializer, client_id=client_id)


class ExpensePhotoHandler(Handler):
    """Read only: receipt photos are uploaded and removed online."""

    entity = "expense_photos"
    serializer_class = ExpensePhotoSerializer

    def queryset(self, user, organisation_ids):
        return ExpensePhoto.objects.filter(organisation_id__in=_recorded_by(user, organisation_ids))
