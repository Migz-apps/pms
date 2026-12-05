from rest_framework.routers import SimpleRouter

from organisations import views

router = SimpleRouter(trailing_slash=False)
router.register("organisations", views.OrganisationViewSet, basename="organisation")
router.register("memberships", views.MembershipViewSet, basename="membership")

urlpatterns = router.urls
