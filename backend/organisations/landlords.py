"""Landlord access: requested in the app and approved or rejected by the platform team, or
registered directly by the team. Approval creates the landlord's organisation."""

from django.conf import settings
from django.db import transaction
from django.utils import timezone
from django.utils.translation import gettext_lazy as _
from rest_framework.exceptions import ValidationError

from audit import actions
from audit.services import record
from console.rules import check_not_platform_account
from countries.models import Country
from organisations import rules, services
from organisations.models import LandlordApplication, Organisation
from sync.events import record_change
from sync.models import ChangeEvent

Status = LandlordApplication.Status


def _details(application):
    return {
        "organisation_name": [None, application.organisation_name],
        "unit_count": [None, application.unit_count],
        "area": [None, application.area],
    }


def check_can_apply(user):
    check_not_platform_account(user)
    if rules.is_approved_landlord(user):
        raise ValidationError(
            _("You already have landlord access: add organisations from the app."),
            code="already_landlord",
        )
    if user.landlord_applications.filter(status=Status.PENDING).exists():
        raise ValidationError(
            _("Your request is already waiting for review."), code="application_pending"
        )


@transaction.atomic
def apply(request, serializer):
    check_can_apply(request.user)
    application = serializer.save(user=request.user)
    record(
        actions.LANDLORD_APPLIED,
        target=application,
        request=request,
        changes=_details(application),
    )
    return application


@transaction.atomic
def approve(request, application):
    """Create the landlord's organisation, with them as its owner."""
    application = LandlordApplication.objects.select_for_update().get(pk=application.pk)
    _check_pending(application)
    organisation = Organisation.objects.create(
        name=application.organisation_name,
        country=Country.objects.get(code=settings.DEFAULT_COUNTRY_CODE),
    )
    services.start_organisation(request, organisation, application.user)
    _review(request, application, Status.APPROVED, organisation=organisation)
    record(
        actions.LANDLORD_APPROVED, target=application, request=request, organisation=organisation
    )
    _event(request, application)
    return application


@transaction.atomic
def reject(request, application, reason):
    application = LandlordApplication.objects.select_for_update().get(pk=application.pk)
    _check_pending(application)
    if not reason.strip():
        raise ValidationError(
            {"rejection_reason": _("Say why, so the applicant knows what to do.")},
            code="reason_required",
        )
    _review(request, application, Status.REJECTED, rejection_reason=reason.strip())
    record(
        actions.LANDLORD_REJECTED,
        target=application,
        request=request,
        changes={"status": [Status.PENDING, Status.REJECTED]},
    )
    _event(request, application)
    return application


@transaction.atomic
def register(request, application, user):
    """The platform team registers a landlord directly: saves the unsaved `application` for
    `user` and approves it at once."""
    check_can_apply(user)
    application.user = user
    application.source = LandlordApplication.Source.ADMIN
    application.status = Status.PENDING
    application.save()
    record(
        actions.LANDLORD_REGISTERED,
        target=application,
        request=request,
        changes=_details(application),
    )
    approved = approve(request, application)
    application.refresh_from_db()
    return approved


def _check_pending(application):
    if application.status != Status.PENDING:
        raise ValidationError(_("This request was already reviewed."), code="not_pending")


def _review(request, application, status, **fields):
    application.status = status
    application.reviewed_by = request.user
    application.reviewed_at = timezone.now()
    for name, value in fields.items():
        setattr(application, name, value)
    application.save()


def _event(request, application):
    """Not synced to phones: recorded so the applicant is notified of the decision."""
    record_change(
        request,
        "landlord_applications",
        application.pk,
        ChangeEvent.Kind.UPDATED,
        organisation_id=application.organisation_id,
        fields=["status"],
        recipient_ids=[application.user_id],
        record=application,
    )
