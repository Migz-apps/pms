from rest_framework.routers import SimpleRouter

from tasks import views

router = SimpleRouter(trailing_slash=False)
router.register("tasks", views.TaskViewSet, basename="task")
router.register("task-updates", views.TaskUpdateViewSet, basename="task-update")
router.register("task-photos", views.TaskPhotoViewSet, basename="task-photo")

urlpatterns = router.urls
