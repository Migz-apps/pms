"""The tenant's side: their own leases (to read and confirm) and joining a landlord with an
invitation code. Online only. Tenants are not members of the organisation: these views are
scoped to the caller's own tenant records instead (TenantScopedMixin)."""

from django.db.models import Prefetch
from django.shortcuts import get_object_or_404
from rest_framework import mixins, status, viewsets
from rest_framework.decorators import action
from rest_framework.response import Response
from rest_framework.views import APIView

from tenancies import invitations, services
from tenancies.models import DepositEntry, Lease, LeaseDocument
from tenancies.tenant_serializers import RedeemSerializer, TenantLeaseSerializer
from tenancies.views import document_response


def scoped_to_tenant(queryset, user, path="tenant"):
    """Only records of `user`'s own tenant records (reached through `path`), in
    organisations still open."""
    return queryset.filter(
        **{
            f"{path}__user": user,
            f"{path}__archived_at__isnull": True,
            "organisation__closed_at__isnull": True,
        }
    )


class TenantScopedMixin:
    """For views of organisation data that tenants reach: only records of the caller's own
    tenant records, in organisations still open, are ever returned."""

    # How the records reach their tenant record, e.g. "payment__lease__tenant".
    tenant_path = "tenant"

    def get_queryset(self):
        return scoped_to_tenant(super().get_queryset(), self.request.user, self.tenant_path)


class MyLeaseViewSet(
    TenantScopedMixin, mixins.ListModelMixin, mixins.RetrieveModelMixin, viewsets.GenericViewSet
):
    """The caller's leases, newest first, with what they confirm and their deposit."""

    queryset = (
        Lease.objects.select_related("organisation", "unit__building")
        .prefetch_related(
            Prefetch("documents", LeaseDocument.objects.order_by("position")),
            Prefetch("deposit_entries", DepositEntry.objects.order_by("entry_date", "created_at")),
        )
        .order_by("-start_date")
    )
    serializer_class = TenantLeaseSerializer

    @action(detail=True, methods=["post"])
    def acknowledge(self, request, pk=None):
        lease = services.acknowledge(request, self.get_object())
        return Response(self.get_serializer(lease).data)

    @action(detail=True, methods=["get"], url_path=r"documents/(?P<document_id>[^/.]+)/file")
    def document_file(self, request, pk=None, document_id=None):
        document = get_object_or_404(LeaseDocument, lease=self.get_object(), pk=document_id)
        return document_response(document)


class RedeemInvitationView(APIView):
    """POST {code}: joins the landlord who gave the code, as the tenant it was made for."""

    def post(self, request):
        serializer = RedeemSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        tenant = invitations.redeem(request, serializer.validated_data["code"])
        return Response(
            {"organisation": {"id": str(tenant.organisation_id), "name": tenant.organisation.name}},
            status=status.HTTP_200_OK,
        )
