"""Personal details encrypted at rest, and keyed fingerprints to find them again.

Encrypted values use a fresh random IV, so the same phone number never encrypts to the same
text: they cannot be searched or made unique. Each encrypted column that needs that gets a
fingerprint column (a keyed HMAC of the normalised value) with the index and uniqueness rules.
Keys live in the environment (FIELD_ENCRYPTION_KEYS, FIELD_FINGERPRINT_KEY), never in the
database or the repo.
"""

import hashlib
import hmac
from functools import cache

from cryptography.fernet import Fernet, MultiFernet
from django import forms
from django.conf import settings
from django.core.signals import setting_changed
from django.db import models
from django.db.models.lookups import IsNull


@cache
def _fernet():
    # The first key encrypts; every key can decrypt, so keys can be rotated.
    return MultiFernet([Fernet(key) for key in settings.FIELD_ENCRYPTION_KEYS])


def _reset_keys(*, setting, **kwargs):
    if setting == "FIELD_ENCRYPTION_KEYS":
        _fernet.cache_clear()


setting_changed.connect(_reset_keys)


def encrypt(value):
    return _fernet().encrypt(value.encode()).decode()


def decrypt(token):
    return _fernet().decrypt(token.encode()).decode()


def keyed_hash(purpose, value):
    """HMAC-SHA256 of `value`. `purpose` keeps hashes made for different uses apart."""
    message = f"{purpose}:{value}".encode()
    return hmac.new(settings.FIELD_FINGERPRINT_KEY.encode(), message, hashlib.sha256).hexdigest()


def fingerprint(value):
    """Stable lookup key for a normalised phone number or email; None stays None."""
    return None if value is None else keyed_hash("lookup", value)


def contact_fingerprint(field, value):
    """Fingerprint of a phone number (already in international format) or an email.
    Emails are lower-cased first: the same address in other capitals is the same account."""
    if not value:
        return None
    return fingerprint(value.lower() if field == "email" else value)


class EncryptedTextField(models.TextField):
    """Text stored encrypted. Only "is null" lookups work: filter on the fingerprint instead."""

    def from_db_value(self, value, expression, connection):
        return None if value is None else decrypt(value)

    def get_prep_value(self, value):
        value = super().get_prep_value(value)
        return None if value in (None, "") else encrypt(value)

    def get_lookup(self, lookup_name):
        return IsNull if lookup_name == "isnull" else None

    def formfield(self, **kwargs):
        # A single-line input, as for the plain text field it replaces.
        defaults = {"form_class": forms.CharField, "widget": forms.TextInput}
        return super().formfield(**{**defaults, **kwargs})
