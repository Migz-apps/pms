"""Account changes shared by the API views: sign-in, devices and profile. Each writes its
audit event in the same transaction as the change."""

from django.conf import settings
from django.core.exceptions import ValidationError as DjangoValidationError
from django.db import IntegrityError, transaction
from django.utils import timezone
from django.utils.translation import gettext_lazy as _
from rest_framework.exceptions import PermissionDenied, ValidationError

from accounts.models import FINGERPRINT_FIELDS, DeviceToken, User
from audit import actions
from audit.services import record

LANGUAGE_CODES = frozenset(code for code, _name in settings.LANGUAGES)
# Personal details changed: the audit log says which field changed, never its value.
HIDDEN = "hidden"


def contact_field(destination):
    return "email" if "@" in destination else "phone"


@transaction.atomic
def sign_in(request, challenge, device_name="", language=None):
    """Sign in (or sign up) the owner of the phone or email a code was sent to.

    Returns (user, token, created). The account is only created here, once the code proved
    the person owns the phone or email.
    """
    field = contact_field(challenge.destination)
    lookup = {FINGERPRINT_FIELDS[field]: challenge.destination_fingerprint}
    user = User.objects.select_for_update().filter(**lookup).first()
    created = False
    if user is None:
        user, created = _create_account(field, challenge.destination, language, lookup)
    if not user.is_active:
        raise PermissionDenied(
            _("This account is suspended. Contact support."), code="account_suspended"
        )

    update_fields = ["last_login", "updated_at"]
    user.last_login = timezone.now()
    if language in LANGUAGE_CODES and language != user.preferred_language:
        user.preferred_language = language
        update_fields.append("preferred_language")
    if user.deletion_requested_at is not None:
        user.deletion_requested_at = None
        update_fields.append("deletion_requested_at")
        record(actions.ACCOUNT_DELETION_CANCELLED, target=user, request=request, actor=user)
    user.save(update_fields=update_fields)

    device, token = DeviceToken.objects.create(user=user, device_name=device_name)
    if created:
        record(actions.ACCOUNT_CREATED, target=user, request=request, actor=user)
    record(
        actions.ACCOUNT_SIGNED_IN,
        target=user,
        request=request,
        actor=user,
        changes={"device": [None, str(device.device_id)]},
    )
    return user, token, created


def _create_account(field, destination, language, lookup):
    """(user, created). Another sign-up for the same phone or email may win the race."""
    language = language if language in LANGUAGE_CODES else settings.LANGUAGE_CODE
    try:
        with transaction.atomic():
            user = User.objects.create_user(**{field: destination}, preferred_language=language)
    except (IntegrityError, DjangoValidationError):
        return User.objects.select_for_update().get(**lookup), False
    return user, True


@transaction.atomic
def sign_out_device(request, device):
    action = (
        actions.ACCOUNT_SIGNED_OUT
        if device.pk == getattr(request.auth, "pk", None)
        else actions.ACCOUNT_DEVICE_SIGNED_OUT
    )
    record(
        action,
        target=request.user,
        request=request,
        changes={"device": [str(device.device_id), None]},
    )
    device.delete()


@transaction.atomic
def update_profile(request, serializer):
    before = {name: getattr(serializer.instance, name) for name in serializer.validated_data}
    user = serializer.save()
    changes = {
        name: (
            [before[name], getattr(user, name)]
            if name == "preferred_language"
            else [HIDDEN, HIDDEN]
        )
        for name in before
        if before[name] != getattr(user, name)
    }
    if changes:
        record(actions.ACCOUNT_PROFILE_UPDATED, target=user, request=request, changes=changes)
    return user


@transaction.atomic
def change_contact(request, challenge):
    """Replace the account's phone or email with the one the code was sent to."""
    user = User.objects.select_for_update().get(pk=request.user.pk)
    field = contact_field(challenge.destination)
    setattr(user, field, challenge.destination)
    try:
        user.validate_unique(exclude={"phone", "email"} - {field})
    except DjangoValidationError:
        raise ValidationError(
            {"identifier": _("Another account already uses this.")}, code="contact_in_use"
        ) from None
    user.save(update_fields=[field, "updated_at"])
    record(
        actions.ACCOUNT_CONTACT_CHANGED,
        target=user,
        request=request,
        changes={field: [HIDDEN, HIDDEN]},
    )
    return user
