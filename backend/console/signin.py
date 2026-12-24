"""Signing in to the console, in two steps: the phone number or email with the password, then
the one-time code sent to that same phone or email. The password comes first, so nobody can
make the platform send codes by knowing a phone number.

A new team member, or one whose sign-in was reset, has no password yet: they prove the phone
or email with a code and choose a password. Answers never say whether an account exists or
belongs to the team. Messages are in English: the console is English only.
"""

import uuid
from datetime import timedelta

from django.contrib.auth import login, password_validation, update_session_auth_hash
from django.contrib.auth.hashers import make_password
from django.core.exceptions import ValidationError as DjangoValidationError
from django.db import transaction
from django.utils import timezone
from rest_framework.exceptions import Throttled, ValidationError

from accounts import codes
from accounts.models import SignInCode, User
from audit import actions
from audit.services import record
from console.models import PasswordFailure
from console.permissions import SIGNED_IN_AT, member_of

Purpose = SignInCode.Purpose
WRONG_PASSWORD = "The phone number, email or password is wrong."  # noqa: S105 (a message)
# Wrong passwords before sign-in waits: per account in FAILURE_WINDOW, per address an hour.
FAILURES_PER_ACCOUNT = 5
FAILURE_WINDOW = timedelta(minutes=15)
FAILURES_PER_ADDRESS = 20
ADDRESS_WINDOW = timedelta(hours=1)
SIGN_IN_BACKEND = "accounts.backends.PhoneOrEmailBackend"


class TooManyTries(Throttled):
    default_code = "too_many_tries"
    default_detail = "Too many wrong passwords. Wait, then try again."


def find_account(identifier):
    """The account of a phone number or email, or None; the identifier must be valid."""
    _field, destination = codes.normalized_destination(identifier)
    try:
        return User.objects.get_by_phone_or_email(destination)
    except User.DoesNotExist:
        return None


def _is_team_account(user):
    return user is not None and user.is_active and member_of(user) is not None


def _check_failures(user, ip_address):
    now = timezone.now()
    failures = PasswordFailure.objects
    if ip_address and (
        failures.filter(ip_address=ip_address, created_at__gt=now - ADDRESS_WINDOW).count()
        >= FAILURES_PER_ADDRESS
    ):
        raise TooManyTries(wait=int(ADDRESS_WINDOW.total_seconds()))
    if user is not None and (
        failures.filter(user=user, created_at__gt=now - FAILURE_WINDOW).count()
        >= FAILURES_PER_ACCOUNT
    ):
        raise TooManyTries(wait=int(FAILURE_WINDOW.total_seconds()))


def check_password(request, user, password, field="password"):
    """Raises (and counts the failure) unless `password` is the team account's password."""
    ip_address = request.META.get("REMOTE_ADDR")
    _check_failures(user, ip_address)
    if _is_team_account(user) and user.has_usable_password():
        right = user.check_password(password)
    else:
        # The same time spent as checking a real password, so timing tells nothing.
        make_password(password)
        right = False
    if not right:
        PasswordFailure.objects.create(user=user, ip_address=ip_address)
        raise ValidationError({field: WRONG_PASSWORD}, code="wrong_password")


def send_sign_in_code(request, identifier, password):
    """First step: the right password sends a code to the account's phone or email."""
    user = find_account(identifier)
    check_password(request, user, password)
    return codes.request_code(request, identifier, Purpose.CONSOLE_SIGN_IN, user=user)


def sign_in_with_code(request, challenge_id, code):
    """Second step: the right code opens the console session."""
    challenge = codes.check_code(
        challenge_id, code, Purpose.CONSOLE_SIGN_IN, user=_challenge_user_id(challenge_id)
    )
    user = User.objects.get(pk=challenge.user_id)
    if not _is_team_account(user):
        raise ValidationError({"code": codes.INVALID_CODE}, code="invalid_code")
    _open_session(request, user)
    return user


def send_setup_code(request, identifier):
    """A team member without a password asks for a code to choose one. Returns a challenge ID
    in every case; a code is only sent when the account is waiting for its password."""
    user = find_account(identifier)
    if _is_team_account(user) and not user.has_usable_password():
        return codes.request_code(request, identifier, Purpose.CONSOLE_SETUP, user=user).pk
    return uuid.uuid4()


def choose_password(request, challenge_id, code, password):
    """The right code and an acceptable password: the password is set and the session opens.
    The password is checked first, so a weak one does not use up the code. The code is
    checked outside the transaction below, so a wrong try stays counted."""
    user_id = _challenge_user_id(challenge_id)
    _validate(password, User.objects.filter(pk=user_id).first())
    codes.check_code(challenge_id, code, Purpose.CONSOLE_SETUP, user=user_id)
    with transaction.atomic():
        user = User.objects.select_for_update().get(pk=user_id)
        if not _is_team_account(user) or user.has_usable_password():
            raise ValidationError({"code": codes.INVALID_CODE}, code="invalid_code")
        user.set_password(password)
        user.save(update_fields=("password", "updated_at"))
        record(actions.PLATFORM_PASSWORD_SET, target=user, request=request, actor=user)
        _open_session(request, user)
    return user


def change_password(request, current, new):
    """The current password is checked outside the transaction, so a wrong one stays
    counted."""
    check_password(request, request.user, current, field="current_password")
    _validate(new, request.user, field="new_password")
    with transaction.atomic():
        user = User.objects.select_for_update().get(pk=request.user.pk)
        user.set_password(new)
        user.save(update_fields=("password", "updated_at"))
        # This session stays; every other one ends with the old password.
        update_session_auth_hash(_django(request), user)
        record(actions.PLATFORM_PASSWORD_CHANGED, target=user, request=request)


def _validate(password, user, field="password"):
    try:
        password_validation.validate_password(password, user)
    except DjangoValidationError as error:
        raise ValidationError({field: error.messages}, code="weak_password") from None


def _challenge_user_id(challenge_id):
    try:
        challenge_id = uuid.UUID(str(challenge_id))
    except ValueError:
        return None
    return (
        SignInCode.objects.filter(
            pk=challenge_id, purpose__in=(Purpose.CONSOLE_SIGN_IN, Purpose.CONSOLE_SETUP)
        )
        .values_list("user_id", flat=True)
        .first()
    )


def _django(request):
    """Django's own request behind a REST framework one."""
    return getattr(request, "_request", request)


def _open_session(request, user):
    login(_django(request), user, backend=SIGN_IN_BACKEND)
    request.session[SIGNED_IN_AT] = timezone.now().timestamp()
    record(actions.PLATFORM_SIGNED_IN, target=user, request=request, actor=user)
