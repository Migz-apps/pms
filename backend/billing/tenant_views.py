"""The tenant's side of billing: what they were charged and what they paid, with receipts,
on their own leases only. Read only and online only, like the rest of the tenant side
(see tenancies.tenant_views)."""

from rest_framework import viewsets
from rest_framework.decorators import action
from rest_framework.response import Response
from rest_framework.views import APIView

from billing.models import Invoice, Payment, Receipt
from billing.tenant_serializers import (
    OrganisationQuerySerializer,
    TenantInvoiceSerializer,
    TenantPaymentSerializer,
)
from billing.views import receipt_response
from tenancies.tenant_views import TenantScopedMixin, scoped_to_tenant


class MyBillingView(APIView):
    """GET ?organisation=<id>: the charges and payments (with their receipts and reversals)
    of every lease the caller rents from that landlord, oldest first."""

    def get(self, request):
        query = OrganisationQuerySerializer(data=request.query_params)
        query.is_valid(raise_exception=True)
        organisation_id = query.validated_data["organisation"]
        invoices = scoped_to_tenant(
            Invoice.objects.filter(organisation_id=organisation_id).select_related("reversal"),
            request.user,
            "lease__tenant",
        )
        payments = scoped_to_tenant(
            Payment.objects.filter(organisation_id=organisation_id).select_related(
                "receipt", "reversal"
            ),
            request.user,
            "lease__tenant",
        )
        return Response(
            {
                "invoices": TenantInvoiceSerializer(invoices, many=True).data,
                "payments": TenantPaymentSerializer(payments, many=True).data,
            }
        )


class MyReceiptViewSet(TenantScopedMixin, viewsets.GenericViewSet):
    """The receipts of the caller's own payments, as PDFs."""

    queryset = Receipt.objects.select_related("payment")
    tenant_path = "payment__lease__tenant"

    @action(detail=True, methods=["get"])
    def pdf(self, request, pk=None):
        return receipt_response(self.get_object())
