import uuid

from django.conf import settings
from django.contrib.auth.models import AbstractBaseUser, PermissionsMixin
from django.core.exceptions import ValidationError
from django.core.validators import RegexValidator, validate_email
from django.db import models
from django.utils.translation import gettext_lazy as _
from knox.models import AbstractAuthToken

from accounts.encryption import EncryptedTextField, contact_fingerprint
from accounts.managers import UserManager
from core.models import BaseModel

# International (E.164) format, for example +250788123456. Country-specific rules are
# applied on top of this when numbers are entered.
E164_PHONE = RegexValidator(
    r"^\+[1-9]\d{7,14}$", _("Enter the phone number in international format, e.g. +250788123456.")
)
E164_MAX_LENGTH = 16
FINGERPRINT_LENGTH = 64

# Each encrypted contact field and the fingerprint column that keeps it unique and findable.
FINGERPRINT_FIELDS = {"phone": "phone_fingerprint", "email": "email_fingerprint"}
ALREADY_USED = {
    "phone": _("This phone number is already used."),
    "email": _("This email address is already used."),
}


class User(BaseModel, AbstractBaseUser, PermissionsMixin):
    """A person using the platform. Signs in with a phone number (default) or an email."""

    # Encrypted (see accounts.encryption); found and kept unique through the fingerprints.
    phone = EncryptedTextField(null=True, blank=True, validators=[E164_PHONE])
    email = EncryptedTextField(null=True, blank=True, validators=[validate_email])
    phone_fingerprint = models.CharField(  # noqa: DJ001
        max_length=FINGERPRINT_LENGTH, unique=True, null=True, editable=False
    )
    # Of the lower-cased email, so the same address in other capitals is the same account.
    email_fingerprint = models.CharField(  # noqa: DJ001
        max_length=FINGERPRINT_LENGTH, unique=True, null=True, editable=False
    )
    full_name = models.CharField(max_length=150, blank=True)
    preferred_language = models.CharField(
        max_length=8, choices=settings.LANGUAGES, default=settings.LANGUAGE_CODE
    )
    is_active = models.BooleanField(default=True)
    is_staff = models.BooleanField(default=False)
    # Set when the person asks to delete the account; cleared if they sign in again in time.
    deletion_requested_at = models.DateTimeField(null=True, blank=True)
    # Set once personal details are erased. The row stays so money and audit records keep
    # pointing at "a deleted user".
    deleted_at = models.DateTimeField(null=True, blank=True)

    objects = UserManager()

    USERNAME_FIELD = "phone"
    EMAIL_FIELD = "email"
    REQUIRED_FIELDS = ()

    class Meta:
        constraints = (
            models.CheckConstraint(
                condition=models.Q(phone__isnull=False)
                | models.Q(email__isnull=False)
                | models.Q(deleted_at__isnull=False),
                name="user_has_phone_or_email",
                violation_error_message=_("Enter a phone number or an email address."),
            ),
        )

    def __str__(self):
        return self.phone or self.email or str(_("Deleted user"))

    def clean(self):
        super().clean()
        # Empty strings would break uniqueness: several users may have no phone or no email.
        self.phone = self.phone or None
        self.email = self.__class__.objects.normalize_email(self.email) or None

    def set_fingerprints(self):
        for field, column in FINGERPRINT_FIELDS.items():
            setattr(self, column, contact_fingerprint(field, getattr(self, field)))

    def validate_unique(self, exclude=None):
        # The fingerprints are checked here, so errors name the field people typed.
        exclude = set(exclude or ())
        super().validate_unique(exclude=exclude | set(FINGERPRINT_FIELDS.values()))
        self.set_fingerprints()
        others = type(self)._default_manager.all()
        if not self._state.adding:
            others = others.exclude(pk=self.pk)
        errors = {
            field: ValidationError(ALREADY_USED[field], code="unique")
            for field, column in FINGERPRINT_FIELDS.items()
            if field not in exclude
            and getattr(self, column)
            and others.filter(**{column: getattr(self, column)}).exists()
        }
        if errors:
            raise ValidationError(errors)

    def save(self, *args, **kwargs):
        self.set_fingerprints()
        update_fields = kwargs.get("update_fields")
        if update_fields is not None:
            changed = {FINGERPRINT_FIELDS[f] for f in update_fields if f in FINGERPRINT_FIELDS}
            kwargs["update_fields"] = {*update_fields, *changed}
        super().save(*args, **kwargs)


class DeviceToken(AbstractAuthToken):
    """A signed-in device: knox's hashed token, plus what people see in their device list."""

    # Shown to the app instead of the token's digest, which must stay on the server.
    device_id = models.UUIDField(default=uuid.uuid4, unique=True, editable=False)
    device_name = models.CharField(max_length=100, blank=True)
    # Where pushes reach this device (its Firebase installation ID), and whether the person
    # allowed notifications there: all of them, and every essential category (only
    # announcements may be off). Unknown until the app reports them.
    push_address = models.CharField(max_length=255, blank=True)
    notifications_on = models.BooleanField(null=True, blank=True)
    essential_on = models.BooleanField(null=True, blank=True)
    push_updated_at = models.DateTimeField(null=True, blank=True)
    # The phone app's version on this device, told by the app when it changes (and at least
    # weekly), never with every request. Empty until the app says it.
    app_platform = models.CharField(max_length=16, blank=True)
    app_version = models.CharField(max_length=32, blank=True)
    app_build = models.PositiveIntegerField(null=True, blank=True)
    app_reported_at = models.DateTimeField(null=True, blank=True)

    def __str__(self):
        return self.device_name or str(self.device_id)


class SignInCode(BaseModel):
    """A one-time code sent to a phone or email. Only a keyed hash of the code is stored.

    Rows are also the record the sending limits are counted from (accounts.codes).
    """

    class Purpose(models.TextChoices):
        SIGN_IN = "sign_in", "Sign in"
        CHANGE_CONTACT = "change_contact", "Change phone or email"
        # The platform console: the step after the password, and choosing a password.
        CONSOLE_SIGN_IN = "console_sign_in", "Console sign-in"
        CONSOLE_SETUP = "console_setup", "Console password"

    purpose = models.CharField(max_length=16, choices=Purpose.choices)
    destination = EncryptedTextField()
    destination_fingerprint = models.CharField(max_length=FINGERPRINT_LENGTH)
    # The account changing its phone or email; empty for sign-in.
    user = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE, null=True, blank=True, related_name="+"
    )
    code_hash = models.CharField(max_length=FINGERPRINT_LENGTH)
    expires_at = models.DateTimeField()
    failed_attempts = models.PositiveSmallIntegerField(default=0)
    used_at = models.DateTimeField(null=True, blank=True)
    ip_address = models.GenericIPAddressField(null=True, blank=True)

    class Meta:
        indexes = (
            models.Index(
                fields=("destination_fingerprint", "-created_at"), name="code_by_destination"
            ),
            models.Index(fields=("ip_address", "-created_at"), name="code_by_ip"),
            models.Index(fields=("-created_at",), name="code_by_age"),
        )

    def __str__(self):
        return f"{self.get_purpose_display()} code {self.pk}"
