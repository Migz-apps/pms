from django.contrib.auth import get_user_model
from django.contrib.auth.backends import ModelBackend
from django.core.exceptions import ValidationError

from countries.phone import normalize_phone


class PhoneOrEmailBackend(ModelBackend):
    """Password sign-in with either the phone number or the email address."""

    def authenticate(self, request, username=None, password=None, **kwargs):
        user_model = get_user_model()
        identifier = username or kwargs.get(user_model.USERNAME_FIELD)
        if not identifier or password is None:
            return None
        try:
            if "@" not in identifier:
                identifier = normalize_phone(identifier)
            user = user_model.objects.get_by_phone_or_email(identifier)
        except (ValidationError, user_model.DoesNotExist):
            # Hash anyway so response time does not reveal whether the account exists.
            user_model().set_password(password)
            return None
        if user.check_password(password) and self.user_can_authenticate(user):
            return user
        return None
