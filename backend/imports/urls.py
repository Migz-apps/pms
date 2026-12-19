from rest_framework.routers import SimpleRouter

from imports import views

router = SimpleRouter(trailing_slash=False)
router.register("imports", views.ImportViewSet, basename="import")

urlpatterns = router.urls
