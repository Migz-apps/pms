"""Undoing money records after the owner's 7 days: owners of the platform team only, with the
reason, through the same services as in the app (audited, ledger reversed, people told)."""

from django.shortcuts import get_object_or_404
from django.utils import timezone
from rest_framework import serializers, status
from rest_framework.response import Response

from billing import reversals
from billing.models import Invoice, Payment
from billing.serializers import ReversalSerializer
from console.permissions import ConsoleView
from console.roles import PlatformPermission
from expenses import services as expenses
from expenses.models import Expense
from expenses.serializers import ExpenseReversalSerializer
from tenancies import deposits
from tenancies.deposit_serializers import DepositEntrySerializer
from tenancies.models import DepositEntry


class ReasonSerializer(serializers.Serializer):
    reason = serializers.CharField(max_length=300)


class ReversalView(ConsoleView):
    """POST {reason}: reverses the record for its whole amount, dated today."""

    platform_permission = PlatformPermission.REVERSE_MONEY
    model = None

    def post(self, request, pk):
        found = get_object_or_404(self.model.objects.select_related("organisation"), pk=pk)
        reason = ReasonSerializer(data=request.data)
        reason.is_valid(raise_exception=True)
        serializer = self.serializer_for(found, reason.validated_data["reason"])
        serializer.is_valid(raise_exception=True)
        self.reverse(request, serializer)
        return Response(status=status.HTTP_204_NO_CONTENT)

    def context(self, found):
        return {"request": self.request, "organisation": found.organisation}


class PaymentReversalView(ReversalView):
    model = Payment

    def serializer_for(self, payment, reason):
        data = {"payment": str(payment.pk), "reason": reason}
        return ReversalSerializer(data=data, context=self.context(payment))

    def reverse(self, request, serializer):
        reversals.reverse(request, None, serializer, by_platform=True)


class ChargeReversalView(PaymentReversalView):
    model = Invoice

    def serializer_for(self, invoice, reason):
        data = {"invoice": str(invoice.pk), "reason": reason}
        return ReversalSerializer(data=data, context=self.context(invoice))


class DepositReversalView(ReversalView):
    model = DepositEntry

    def serializer_for(self, entry, reason):
        data = {
            "lease": str(entry.lease_id),
            "kind": DepositEntry.Kind.REVERSAL,
            "amount": entry.amount.as_api(),
            "entry_date": timezone.localdate().isoformat(),
            "reason": reason,
            "reverses": str(entry.pk),
        }
        return DepositEntrySerializer(data=data, context=self.context(entry))

    def reverse(self, request, serializer):
        deposits.record(request, None, serializer, by_platform=True)


class ExpenseReversalView(ReversalView):
    model = Expense

    def serializer_for(self, expense, reason):
        data = {"reverses": str(expense.pk), "reason": reason}
        return ExpenseReversalSerializer(data=data, context=self.context(expense))

    def reverse(self, request, serializer):
        expenses.reverse(request, None, serializer, by_platform=True)
