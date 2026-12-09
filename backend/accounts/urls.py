from django.urls import path
from rest_framework.routers import SimpleRouter

from accounts import views

router = SimpleRouter(trailing_slash=False)
router.register("auth/devices", views.DeviceViewSet, basename="device")

urlpatterns = [
    path("auth/code", views.RequestCodeView.as_view(), name="auth-code"),
    path("auth/sign-in", views.SignInView.as_view(), name="auth-sign-in"),
    path("auth/sign-out", views.SignOutView.as_view(), name="auth-sign-out"),
    path("me", views.AccountView.as_view(), name="me"),
    path("me/contact/code", views.RequestContactCodeView.as_view(), name="me-contact-code"),
    path("me/contact", views.ChangeContactView.as_view(), name="me-contact"),
    path("me/deletion", views.DeletionView.as_view(), name="me-deletion"),
    *router.urls,
]
