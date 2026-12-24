"""Landlord approvals: requests for landlord access made in the app, approved or rejected by
the platform team, who can also register a landlord directly (organisations.landlords)."""

from django.db import transaction
from django.shortcuts import get_object_or_404
from rest_framework import serializers, status
from rest_framework.response import Response

from accounts import codes
from accounts.models import User
from console.permissions import ConsoleListView, ConsoleView
from console.roles import PlatformPermission
from console.serializers import contact_of
from console.signin import find_account
from organisations import landlords
from organisations.models import LandlordApplication

Status = LandlordApplication.Status


def application_data(application):
    applicant = application.user
    reviewer = application.reviewed_by
    return {
        "id": str(application.pk),
        "organisation_name": application.organisation_name,
        "unit_count": application.unit_count,
        "area": application.area,
        "status": application.status,
        "source": application.source,
        "created_at": application.created_at,
        "reviewed_at": application.reviewed_at,
        "reviewed_by": reviewer.full_name if reviewer else None,
        "rejection_reason": application.rejection_reason,
        "organisation": str(application.organisation_id) if application.organisation_id else None,
        "applicant": {
            "id": str(applicant.pk),
            "full_name": applicant.full_name,
            "contact": contact_of(applicant),
        },
    }


class RegisterSerializer(serializers.Serializer):
    full_name = serializers.CharField(max_length=150)
    identifier = serializers.CharField(max_length=254)
    organisation_name = serializers.CharField(max_length=150)
    unit_count = serializers.IntegerField(min_value=0)
    area = serializers.CharField(max_length=150)


class ApplicationsView(ConsoleListView):
    """GET ?status=pending|approved|rejected|withdrawn (default pending): requests, newest
    first. POST {full_name, identifier, organisation_name, unit_count, area}: registers a
    landlord directly (their account is made when the phone number or email is new)."""

    @property
    def platform_permission(self):
        if self.request.method == "POST":
            return PlatformPermission.APPROVE_LANDLORDS
        return PlatformPermission.VIEW

    def get_queryset(self):
        status_ = self.request.query_params.get("status", Status.PENDING)
        if status_ not in Status.values:
            raise serializers.ValidationError({"status": "Unknown status."})
        return LandlordApplication.objects.filter(status=status_).select_related(
            "user", "reviewed_by"
        )

    def get(self, request):
        return self.page_of(self.get_queryset(), application_data)

    def post(self, request):
        serializer = RegisterSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        application = _register(request, serializer.validated_data)
        return Response(application_data(application), status=status.HTTP_201_CREATED)


@transaction.atomic
def _register(request, data):
    field, destination = codes.normalized_destination(data["identifier"])
    user = find_account(data["identifier"]) or User.objects.create_user(
        **{field: destination}, full_name=data["full_name"]
    )
    application = LandlordApplication(
        organisation_name=data["organisation_name"],
        unit_count=data["unit_count"],
        area=data["area"],
    )
    landlords.register(request, application, user)
    return LandlordApplication.objects.select_related("user", "reviewed_by").get(pk=application.pk)


class DecisionView(ConsoleView):
    platform_permission = PlatformPermission.APPROVE_LANDLORDS

    def application(self, pk):
        return get_object_or_404(LandlordApplication, pk=pk)

    def answer(self, application):
        application = LandlordApplication.objects.select_related("user", "reviewed_by").get(
            pk=application.pk
        )
        return Response(application_data(application))


class ApproveView(DecisionView):
    """POST: approves a waiting request, which creates the landlord's organisation."""

    def post(self, request, pk):
        return self.answer(landlords.approve(request, self.application(pk)))


class RejectView(DecisionView):
    """POST {reason}: rejects a waiting request; the applicant sees the reason."""

    def post(self, request, pk):
        reason = str(request.data.get("reason", ""))
        return self.answer(landlords.reject(request, self.application(pk), reason))
