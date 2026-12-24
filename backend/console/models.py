from django.conf import settings
from django.db import models

from core.models import BaseModel


class PlatformRole(models.TextChoices):
    OWNER = "owner", "Owner"
    SUPPORT = "support", "Support"


class PlatformMember(BaseModel):
    """An account of the platform team, which signs in to the console only. The founding
    owner (the account's `is_superuser`, made by `create_platform_owner`) is the only one who
    adds, changes and removes the others."""

    user = models.OneToOneField(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="platform_member"
    )
    role = models.CharField(max_length=16, choices=PlatformRole.choices)
    added_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name="+",
    )

    def __str__(self):
        return f"{self.user} ({self.get_role_display()})"

    @property
    def is_founding_owner(self):
        return self.role == PlatformRole.OWNER and self.user.is_superuser


class PasswordFailure(BaseModel):
    """A wrong console password. Sign-in waits after too many, per account and per address;
    rows for unknown accounts count for the address only."""

    user = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        null=True,
        blank=True,
        related_name="+",
    )
    ip_address = models.GenericIPAddressField(null=True, blank=True)

    class Meta:
        indexes = (
            models.Index(fields=("user", "-created_at"), name="password_failure_by_user"),
            models.Index(fields=("ip_address", "-created_at"), name="password_failure_by_ip"),
        )

    def __str__(self):
        return f"Wrong password at {self.created_at:%Y-%m-%d %H:%M}"


class AppPlatform(models.TextChoices):
    ANDROID = "android", "Android"
    IOS = "ios", "iOS"


class DailyStat(models.Model):
    """The platform's figures at the end of one day (record_daily_stats), kept for growth:
    who was active then cannot be worked out later, as signed-out devices leave no trace."""

    day = models.DateField(unique=True)
    accounts = models.PositiveIntegerField()
    landlords = models.PositiveIntegerField()
    organisations = models.PositiveIntegerField()
    buildings = models.PositiveIntegerField()
    units = models.PositiveIntegerField()
    units_let = models.PositiveIntegerField()
    tenants = models.PositiveIntegerField()
    active_1d = models.PositiveIntegerField()
    active_7d = models.PositiveIntegerField()
    active_30d = models.PositiveIntegerField()

    def __str__(self):
        return f"Figures of {self.day}"


class AppVersionPolicy(BaseModel):
    """The oldest phone app build still allowed per platform; older ones are asked to update.
    Builds are compared by number (Android's versionCode), the version is shown."""

    platform = models.CharField(max_length=16, choices=AppPlatform.choices, unique=True)
    minimum_build = models.PositiveIntegerField()
    minimum_version = models.CharField(max_length=32)
    set_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name="+",
    )

    def __str__(self):
        return f"{self.get_platform_display()} {self.minimum_version} ({self.minimum_build})"


class AppVersionCount(models.Model):
    """Devices used in the 30 days before a week's count (summarise_app_versions), per app
    version. Devices that never said their version are counted with an empty platform."""

    week = models.DateField(help_text="The Monday of the week counted.")
    platform = models.CharField(max_length=16, blank=True)
    version = models.CharField(max_length=32, blank=True)
    build = models.PositiveIntegerField(null=True, blank=True)
    devices = models.PositiveIntegerField()

    class Meta:
        indexes = (models.Index(fields=("-week",), name="app_version_count_by_week"),)

    def __str__(self):
        return f"{self.week}: {self.platform} {self.version} x{self.devices}"
