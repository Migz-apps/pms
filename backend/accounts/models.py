from django.conf import settings
from django.contrib.auth.models import AbstractBaseUser, PermissionsMixin
from django.core.validators import RegexValidator
from django.db import models
from django.db.models.functions import Lower
from django.utils.translation import gettext_lazy as _

from accounts.managers import UserManager
from core.models import BaseModel

# International (E.164) format, for example +250788123456. Country-specific rules are
# applied on top of this when numbers are entered.
E164_PHONE = RegexValidator(
    r"^\+[1-9]\d{7,14}$", _("Enter the phone number in international format, e.g. +250788123456.")
)
E164_MAX_LENGTH = 16


class User(BaseModel, AbstractBaseUser, PermissionsMixin):
    """A person using the platform. Signs in with a phone number (default) or an email."""

    phone = models.CharField(
        max_length=E164_MAX_LENGTH, unique=True, null=True, blank=True, validators=[E164_PHONE]
    )
    # NULL rather than "" when missing, so users without an email don't collide on the
    # case-insensitive unique constraint below.
    email = models.EmailField(null=True, blank=True)  # noqa: DJ001
    full_name = models.CharField(max_length=150, blank=True)
    preferred_language = models.CharField(
        max_length=8, choices=settings.LANGUAGES, default=settings.LANGUAGE_CODE
    )
    is_active = models.BooleanField(default=True)
    is_staff = models.BooleanField(default=False)

    objects = UserManager()

    USERNAME_FIELD = "phone"
    EMAIL_FIELD = "email"
    REQUIRED_FIELDS = ()

    class Meta:
        constraints = (
            models.CheckConstraint(
                condition=models.Q(phone__isnull=False) | models.Q(email__isnull=False),
                name="user_has_phone_or_email",
                violation_error_message=_("Enter a phone number or an email address."),
            ),
            models.UniqueConstraint(
                Lower("email"),
                name="user_email_unique_ignoring_case",
                violation_error_message=_("This email address is already used."),
            ),
        )

    def __str__(self):
        return self.phone or self.email

    def clean(self):
        super().clean()
        # Empty strings would break uniqueness: several users may have no phone or no email.
        self.phone = self.phone or None
        self.email = self.__class__.objects.normalize_email(self.email) or None
