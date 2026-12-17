from django.urls import path
from rest_framework.routers import SimpleRouter

from billing import tenant_views, views

router = SimpleRouter(trailing_slash=False)
router.register("invoices", views.InvoiceViewSet, basename="invoice")
router.register("payments", views.PaymentViewSet, basename="payment")
router.register("receipts", views.ReceiptViewSet, basename="receipt")
router.register("reversals", views.ReversalViewSet, basename="reversal")
router.register("my-receipts", tenant_views.MyReceiptViewSet, basename="my-receipt")

urlpatterns = [
    path("my-billing", tenant_views.MyBillingView.as_view(), name="my-billing"),
    *router.urls,
]
