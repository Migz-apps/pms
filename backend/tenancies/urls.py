from django.urls import path
from rest_framework.routers import SimpleRouter

from tenancies import tenant_views, views

router = SimpleRouter(trailing_slash=False)
router.register("tenants", views.TenantViewSet, basename="tenant")
router.register("leases", views.LeaseViewSet, basename="lease")
router.register("deposit-entries", views.DepositEntryViewSet, basename="deposit-entry")
router.register("lease-documents", views.LeaseDocumentViewSet, basename="lease-document")
router.register("tenant-invitations", views.TenantInvitationViewSet, basename="tenant-invitation")
router.register("my-leases", tenant_views.MyLeaseViewSet, basename="my-lease")

urlpatterns = [
    path(
        "invitations/redeem",
        tenant_views.RedeemInvitationView.as_view(),
        name="redeem-invitation",
    ),
    *router.urls,
]
