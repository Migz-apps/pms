from django.utils.translation import gettext_lazy as _
from rest_framework import serializers
from rest_framework.exceptions import ValidationError
from rest_framework.generics import GenericAPIView
from rest_framework.permissions import BasePermission, IsAuthenticated

from core.api.pagination import NewestFirstCursorPagination
from core.money import Money
from ledger.balances import GROUPS, balances
from ledger.posting import organisation_currency
from organisations.permissions import MANAGERS_ONLY
from organisations.roles import Permission
from organisations.scoping import get_active_membership


class CanSeeMoney(BasePermission):
    """Balances are money: owners and managers only, like leases and deposits."""

    message = MANAGERS_ONLY
    code = "role_not_allowed"

    def has_permission(self, request, view):
        return get_active_membership(request).can(Permission.VIEW_LEASES)


class BalancePagination(NewestFirstCursorPagination):
    """Pages through balance rows by the ID they are grouped by."""

    ordering = "group"

    def _get_position_from_instance(self, instance, ordering):
        return str(instance[ordering[0].lstrip("-")])


class BalanceSerializer(serializers.Serializer):
    id = serializers.CharField(source="group")
    owed = serializers.SerializerMethodField()
    deposit_held = serializers.SerializerMethodField()

    def _money(self, hundredths):
        return Money(hundredths, self.context["currency"]).as_api()

    def get_owed(self, row):
        return self._money(row["owed"])

    def get_deposit_held(self, row):
        return self._money(row["deposit_held"])


class BalanceListView(GenericAPIView):
    """GET /balances?by=tenant|unit|building|organisation: what tenants owe and the deposits
    held, in the organisation named by the X-Organisation-ID header."""

    permission_classes = (IsAuthenticated, CanSeeMoney)
    pagination_class = BalancePagination
    serializer_class = BalanceSerializer

    def get(self, request):
        by = request.query_params.get("by", "")
        if by not in GROUPS:
            raise ValidationError(
                {"by": _("Choose one of: %(groups)s.") % {"groups": ", ".join(GROUPS)}},
                code="invalid",
            )
        organisation = get_active_membership(request).organisation
        page = self.paginate_queryset(balances(organisation, by))
        serializer = self.get_serializer(
            page, many=True, context={"currency": organisation_currency(organisation)}
        )
        return self.get_paginated_response(serializer.data)
