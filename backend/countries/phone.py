"""Phone number rules, driven by each country's settings instead of a global rule set."""

import re

from django.conf import settings
from django.core.exceptions import ValidationError
from django.utils.translation import gettext_lazy as _

from countries.models import Country

SEPARATORS = re.compile(r"[\s\-().]")
INTERNATIONAL_PREFIX = "00"
# Limits of the international (E.164) format for countries without their own rules.
E164_MIN_DIGITS = 8
E164_MAX_DIGITS = 15

INVALID_PHONE = _("Enter a valid mobile number, e.g. 0788 123 456 or +250788123456.")


def normalize_phone(raw, country=None):
    """Turn a number as people type it into the international format (+250788123456).

    National numbers ("0788 123 456") are read with the rules of `country`, by default the
    platform's default country. Raises ValidationError when the number is not valid.
    """
    number = SEPARATORS.sub("", raw or "")
    if number.startswith(INTERNATIONAL_PREFIX):
        number = "+" + number[len(INTERNATIONAL_PREFIX) :]
    if number.startswith("+"):
        return _normalize_international(number[1:])

    country = country or Country.objects.get(code=settings.DEFAULT_COUNTRY_CODE)
    if not number.isdigit():
        raise ValidationError(INVALID_PHONE, code="invalid_phone")
    trunk = country.trunk_prefix
    if number.startswith(country.calling_code) and len(number) == (
        len(country.calling_code) + country.national_number_length
    ):
        national = number[len(country.calling_code) :]
    elif trunk and number.startswith(trunk):
        national = number[len(trunk) :]
    else:
        national = number
    return _format(country, national)


def has_phone_rules(phone):
    """Whether `phone` (international format) belongs to a country configured on the
    platform. One-time codes are only sent to these, against SMS fraud."""
    return _country_for(phone.removeprefix("+")) is not None


def _normalize_international(digits):
    if not digits.isdigit() or digits.startswith("0"):
        raise ValidationError(INVALID_PHONE, code="invalid_phone")
    country = _country_for(digits)
    if country is None:
        if not E164_MIN_DIGITS <= len(digits) <= E164_MAX_DIGITS:
            raise ValidationError(INVALID_PHONE, code="invalid_phone")
        return "+" + digits
    return _format(country, digits[len(country.calling_code) :])


def _country_for(digits):
    """The configured country whose calling code starts the number (longest code wins)."""
    matches = [c for c in Country.objects.all() if digits.startswith(c.calling_code)]
    return max(matches, key=lambda c: len(c.calling_code), default=None)


def _format(country, national):
    valid = (
        national.isdigit()
        and len(national) == country.national_number_length
        and national.startswith(tuple(country.mobile_prefixes))
    )
    if not valid:
        raise ValidationError(INVALID_PHONE, code="invalid_phone")
    return f"+{country.calling_code}{national}"
