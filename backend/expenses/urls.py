from rest_framework.routers import SimpleRouter

from expenses import views

router = SimpleRouter(trailing_slash=False)
router.register("expenses", views.ExpenseViewSet, basename="expense")

urlpatterns = router.urls
