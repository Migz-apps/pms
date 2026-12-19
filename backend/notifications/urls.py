from rest_framework.routers import SimpleRouter

from notifications import views

router = SimpleRouter(trailing_slash=False)
router.register("announcements", views.AnnouncementViewSet, basename="announcement")

urlpatterns = router.urls
