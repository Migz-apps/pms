"""One-time codes: sending limits, delivery and checking.

Every phone number or email gets the same answer whether or not an account uses it, so the
API never reveals who has an account. Limits are counted from the SignInCode rows
themselves, so they hold across server processes without a shared cache; two requests
arriving at the same instant may both pass, which only matters at the very edge of a limit.
"""

import secrets
import uuid
from datetime import timedelta
from hmac import compare_digest

from django.conf import settings
from django.core.exceptions import ValidationError as DjangoValidationError
from django.core.validators import validate_email
from django.db import transaction
from django.db.models import Sum
from django.utils import timezone
from django.utils.translation import gettext_lazy as _
from rest_framework.exceptions import Throttled, ValidationError

from accounts.encryption import contact_fingerprint, keyed_hash
from accounts.managers import UserManager
from accounts.models import SignInCode
from accounts.senders import send_code
from countries.phone import has_phone_rules, normalize_phone

CODE_DIGITS = 6
CODE_LIFETIME = timedelta(minutes=5)
RESEND_AFTER = timedelta(seconds=60)
# Wrong tries before a code stops working.
MAX_FAILED_ATTEMPTS = 5
# Wrong tries per phone or email in an hour, across codes: asking for a new code does not
# reset it (NIST SP 800-63B-4).
MAX_FAILED_PER_HOUR = 10
SENDS_PER_HOUR = 5
SENDS_PER_DAY = 10
SENDS_PER_IP_PER_HOUR = 20
HOUR = timedelta(hours=1)
DAY = timedelta(days=1)

INVALID_CODE = _("This code is wrong or has expired. Ask for a new one.")


class TooManyCodes(Throttled):
    default_code = "too_many_codes"
    default_detail = _("Too many codes were asked for. Try again later.")


def normalized_destination(identifier):
    """("phone" or "email", the value in its stored form). Codes go only to emails and to
    phones of countries configured on the platform."""
    identifier = identifier.strip()
    if "@" in identifier:
        try:
            validate_email(identifier)
        except DjangoValidationError as error:
            raise ValidationError({"identifier": error.messages}, code="invalid_email") from None
        return "email", UserManager.normalize_email(identifier)
    try:
        phone = normalize_phone(identifier)
    except DjangoValidationError as error:
        raise ValidationError({"identifier": error.messages}, code="invalid_phone") from None
    if not has_phone_rules(phone):
        raise ValidationError(
            {"identifier": _("Codes cannot be sent to this country yet. Use an email.")},
            code="country_not_supported",
        )
    return "phone", phone


def _code_hash(destination_fingerprint, code):
    return keyed_hash("sign-in-code", f"{destination_fingerprint}:{code}")


def _wait_until(oldest, window, now):
    return max(1, int((oldest + window - now).total_seconds()) + 1)


def _check_send_limits(destination_fingerprint, ip_address, now):
    sent = SignInCode.objects.filter(destination_fingerprint=destination_fingerprint)
    last_day = list(
        sent.filter(created_at__gt=now - DAY)
        .order_by("-created_at")
        .values_list("created_at", flat=True)
    )
    if last_day and last_day[0] > now - RESEND_AFTER:
        raise TooManyCodes(wait=_wait_until(last_day[0], RESEND_AFTER, now))
    last_hour = [t for t in last_day if t > now - HOUR]
    if len(last_hour) >= SENDS_PER_HOUR:
        raise TooManyCodes(wait=_wait_until(last_hour[-1], HOUR, now))
    if len(last_day) >= SENDS_PER_DAY:
        raise TooManyCodes(wait=_wait_until(last_day[-1], DAY, now))
    if ip_address and (
        SignInCode.objects.filter(ip_address=ip_address, created_at__gt=now - HOUR).count()
        >= SENDS_PER_IP_PER_HOUR
    ):
        raise TooManyCodes(wait=int(HOUR.total_seconds()))
    today = timezone.localtime(now).replace(hour=0, minute=0, second=0, microsecond=0)
    if SignInCode.objects.filter(created_at__gte=today).count() >= (
        settings.SIGN_IN_CODES_DAILY_LIMIT
    ):
        raise TooManyCodes(wait=_wait_until(today, DAY, now))


def request_code(request, identifier, purpose, user=None):
    """Create and send a code for `identifier`; returns the SignInCode."""
    field, destination = normalized_destination(identifier)
    destination_fingerprint = contact_fingerprint(field, destination)
    now = timezone.now()
    ip_address = request.META.get("REMOTE_ADDR")
    _check_send_limits(destination_fingerprint, ip_address, now)
    code = f"{secrets.randbelow(10**CODE_DIGITS):0{CODE_DIGITS}d}"
    challenge = SignInCode.objects.create(
        purpose=purpose,
        destination=destination,
        destination_fingerprint=destination_fingerprint,
        user=user,
        code_hash=_code_hash(destination_fingerprint, code),
        expires_at=now + CODE_LIFETIME,
        ip_address=ip_address,
    )
    send_code(destination, code)
    return challenge


def check_code(challenge_id, code, purpose, user=None):
    """The SignInCode if `code` is right, now used up; raises otherwise. A wrong try is
    counted even though the request fails."""
    with transaction.atomic():
        challenge = _open_challenge(challenge_id, purpose, user)
        failures = _recent_failures(challenge.destination_fingerprint)
        matches = compare_digest(
            challenge.code_hash, _code_hash(challenge.destination_fingerprint, str(code))
        )
        if failures < MAX_FAILED_PER_HOUR:
            if matches:
                challenge.used_at = timezone.now()
            else:
                challenge.failed_attempts += 1
            challenge.save(update_fields=("used_at", "failed_attempts", "updated_at"))
    if failures >= MAX_FAILED_PER_HOUR:
        raise TooManyCodes(wait=int(HOUR.total_seconds()))
    if not matches:
        raise ValidationError({"code": INVALID_CODE}, code="invalid_code")
    return challenge


def _open_challenge(challenge_id, purpose, user):
    try:
        challenge_id = uuid.UUID(str(challenge_id))
    except ValueError:
        challenge_id = None
    challenge = (
        SignInCode.objects.select_for_update()
        .filter(pk=challenge_id, purpose=purpose, user=user, used_at__isnull=True)
        .first()
        if challenge_id
        else None
    )
    if (
        challenge is None
        or challenge.expires_at <= timezone.now()
        or challenge.failed_attempts >= MAX_FAILED_ATTEMPTS
    ):
        raise ValidationError({"code": INVALID_CODE}, code="invalid_code")
    return challenge


def _recent_failures(destination_fingerprint):
    return (
        SignInCode.objects.filter(
            destination_fingerprint=destination_fingerprint,
            created_at__gt=timezone.now() - HOUR,
        ).aggregate(total=Sum("failed_attempts"))["total"]
        or 0
    )
