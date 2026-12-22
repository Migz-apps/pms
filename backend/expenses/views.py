from rest_framework import mixins, viewsets
from rest_framework.exceptions import PermissionDenied
from rest_framework.permissions import IsAuthenticated

from core.api.idempotency import IdempotentCreateMixin
from expenses import services
from expenses.models import Expense
from expenses.serializers import ExpenseReversalSerializer, ExpenseSerializer
from organisations.permissions import MANAGERS_ONLY
from organisations.roles import Permission
from organisations.scoping import OrganisationScopedMixin


class ExpenseViewSet(
    IdempotentCreateMixin,
    OrganisationScopedMixin,
    mixins.ListModelMixin,
    mixins.RetrieveModelMixin,
    mixins.CreateModelMixin,
    viewsets.GenericViewSet,
):
    """Money paid out, for owners and managers only (?repair=<id> for one repair's costs).
    POST records one; POST {reverses, reason} undoes one."""

    queryset = Expense.objects.all()
    permission_classes = (IsAuthenticated,)

    def initial(self, request, *args, **kwargs):
        super().initial(request, *args, **kwargs)
        if not self.active_membership.can(Permission.RECORD_MONEY):
            raise PermissionDenied(MANAGERS_ONLY, code="role_not_allowed")

    def _reversing(self):
        return self.action == "create" and "reverses" in self.request.data

    def get_serializer_class(self):
        return ExpenseReversalSerializer if self._reversing() else ExpenseSerializer

    def get_serializer_context(self):
        context = super().get_serializer_context()
        if self.request is not None and self.request.user.is_authenticated:
            context["organisation"] = self.active_membership.organisation
        return context

    def get_queryset(self):
        queryset = super().get_queryset()
        repair = self.request.query_params.get("repair")
        if repair and self.action == "list":
            queryset = queryset.filter(repair=repair)
        return queryset

    def perform_create(self, serializer):
        service = services.reverse if self._reversing() else services.record
        serializer.instance = service(self.request, self.active_membership, serializer)
