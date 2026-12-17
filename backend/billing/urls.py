from rest_framework.routers import SimpleRouter

from billing import views

router = SimpleRouter(trailing_slash=False)
router.register("invoices", views.InvoiceViewSet, basename="invoice")
router.register("payments", views.PaymentViewSet, basename="payment")
router.register("receipts", views.ReceiptViewSet, basename="receipt")
router.register("reversals", views.ReversalViewSet, basename="reversal")

urlpatterns = router.urls
