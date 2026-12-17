"""Billing records of the active organisation (X-Organisation-ID header), for owners and
managers. Nothing is changed or deleted: a mistake is undone by a reversal."""

from typing import ClassVar

from django.http import HttpResponse
from django.utils import translation
from rest_framework import mixins, viewsets
from rest_framework.decorators import action
from rest_framework.permissions import IsAuthenticated

from billing import recording, reversals
from billing.models import Invoice, Payment, Receipt, Reversal
from billing.permissions import CanSeeBilling
from billing.receipt_pdf import receipt_pdf
from billing.serializers import (
    InvoiceSerializer,
    PaymentSerializer,
    ReceiptSerializer,
    ReversalSerializer,
)
from core.api.idempotency import IdempotentCreateMixin
from organisations.scoping import OrganisationScopedMixin


class BillingViewSet(
    OrganisationScopedMixin,
    mixins.ListModelMixin,
    mixins.RetrieveModelMixin,
    viewsets.GenericViewSet,
):
    permission_classes = (IsAuthenticated, CanSeeBilling)
    # Narrows lists, e.g. ?lease=<id>: query parameter -> field.
    list_filters: ClassVar[dict[str, str]] = {}

    def get_queryset(self):
        queryset = super().get_queryset()
        if self.action == "list":
            for name, field in self.list_filters.items():
                value = self.request.query_params.get(name)
                if value:
                    queryset = queryset.filter(**{field: value})
        return queryset

    def get_serializer_context(self):
        context = super().get_serializer_context()
        if self.request is not None and self.request.user.is_authenticated:
            context["organisation"] = self.active_membership.organisation
        return context


class InvoiceViewSet(IdempotentCreateMixin, BillingViewSet, mixins.CreateModelMixin):
    """Lists every invoice; POST adds a one-off charge (service charge, utilities, other or
    opening balance)."""

    queryset = Invoice.objects.all()
    serializer_class = InvoiceSerializer
    list_filters: ClassVar[dict[str, str]] = {"lease": "lease"}

    def perform_create(self, serializer):
        recording.add_charge(self.request, self.active_membership, serializer)


class PaymentViewSet(IdempotentCreateMixin, BillingViewSet, mixins.CreateModelMixin):
    """POST records a payment made outside the app; its receipt is made with it."""

    queryset = Payment.objects.all()
    serializer_class = PaymentSerializer
    list_filters: ClassVar[dict[str, str]] = {"lease": "lease"}

    def perform_create(self, serializer):
        recording.record_payment(self.request, self.active_membership, serializer)


class ReceiptViewSet(BillingViewSet):
    queryset = Receipt.objects.select_related("payment")
    serializer_class = ReceiptSerializer
    list_filters: ClassVar[dict[str, str]] = {"lease": "payment__lease", "payment": "payment"}

    @action(detail=True, methods=["get"])
    def pdf(self, request, pk=None):
        """The receipt as a PDF, in the reader's language."""
        receipt = self.get_object()
        with translation.override(request.user.preferred_language or None):
            content = receipt_pdf(receipt)
        response = HttpResponse(content, content_type="application/pdf")
        response["Content-Disposition"] = f'attachment; filename="{receipt.number}.pdf"'
        response["X-Content-Type-Options"] = "nosniff"
        response["Cache-Control"] = "private, no-store"
        return response


class ReversalViewSet(IdempotentCreateMixin, BillingViewSet, mixins.CreateModelMixin):
    """POST reverses one invoice or one payment (owners, within 7 days)."""

    queryset = Reversal.objects.all()
    serializer_class = ReversalSerializer

    def perform_create(self, serializer):
        reversals.reverse(self.request, self.active_membership, serializer)
