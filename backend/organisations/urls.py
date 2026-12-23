from django.urls import path
from rest_framework.routers import SimpleRouter

from organisations import access_views, invitation_views, views

router = SimpleRouter(trailing_slash=False)
router.register("organisations", views.OrganisationViewSet, basename="organisation")
router.register("memberships", views.MembershipViewSet, basename="membership")
router.register(
    "landlord-applications",
    access_views.LandlordApplicationViewSet,
    basename="landlord-application",
)
router.register(
    "my-tenant-requests", access_views.MyTenantRequestViewSet, basename="my-tenant-request"
)
router.register("tenant-requests", access_views.TenantRequestViewSet, basename="tenant-request")
router.register(
    "member-invitations", invitation_views.MemberInvitationViewSet, basename="member-invitation"
)
router.register("my-invitations", invitation_views.MyInvitationViewSet, basename="my-invitation")

urlpatterns = [
    path("landlords/find", access_views.FindLandlordView.as_view(), name="find-landlord"),
    path("me/roles", access_views.MyRolesView.as_view(), name="my-roles"),
    *router.urls,
]
