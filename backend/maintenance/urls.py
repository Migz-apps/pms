from rest_framework.routers import SimpleRouter

from maintenance import tenant_views, views

router = SimpleRouter(trailing_slash=False)
router.register("repairs", views.RepairRequestViewSet, basename="repair")
router.register("repair-updates", views.RepairUpdateViewSet, basename="repair-update")
router.register("repair-photos", views.RepairPhotoViewSet, basename="repair-photo")
router.register("my-repairs", tenant_views.MyRepairViewSet, basename="my-repair")
router.register(
    "my-repair-updates", tenant_views.MyRepairUpdateViewSet, basename="my-repair-update"
)
router.register("my-repair-photos", tenant_views.MyRepairPhotoViewSet, basename="my-repair-photo")

urlpatterns = router.urls
