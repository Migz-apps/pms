from django.urls import path
from rest_framework.routers import SimpleRouter

from properties import views

router = SimpleRouter(trailing_slash=False)
router.register("buildings", views.BuildingViewSet, basename="building")
router.register("floors", views.FloorViewSet, basename="floor")
router.register("units", views.UnitViewSet, basename="unit")
router.register("property-photos", views.PropertyPhotoViewSet, basename="property-photo")

urlpatterns = [
    path("address-lookup", views.AddressLookupView.as_view(), name="address-lookup"),
    *router.urls,
]
