from django.core.exceptions import ValidationError
from django.db.models import Q

from accounts.encryption import contact_fingerprint
from countries.phone import normalize_phone


def exact_contact(term):
    """Accounts whose phone or email is exactly `term`, found through the fingerprints: the
    contacts are encrypted, so only a full phone number or email finds anyone."""
    if "@" in term:
        return Q(email_fingerprint=contact_fingerprint("email", term))
    try:
        phone = normalize_phone(term)
    except ValidationError:
        return Q(pk__in=[])
    return Q(phone_fingerprint=contact_fingerprint("phone", phone))
