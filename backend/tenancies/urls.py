from rest_framework.routers import SimpleRouter

from tenancies import views

router = SimpleRouter(trailing_slash=False)
router.register("tenants", views.TenantViewSet, basename="tenant")
router.register("leases", views.LeaseViewSet, basename="lease")
router.register("deposit-entries", views.DepositEntryViewSet, basename="deposit-entry")

urlpatterns = [*router.urls]
