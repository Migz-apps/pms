from django.conf import settings
from django.utils.translation import gettext_lazy as _
from knox.settings import knox_settings
from rest_framework import serializers

from accounts.models import DeviceToken, User
from console.models import AppPlatform

IDENTIFIER_MAX_LENGTH = 254


class CodeRequestSerializer(serializers.Serializer):
    identifier = serializers.CharField(
        max_length=IDENTIFIER_MAX_LENGTH, help_text="Phone number or email."
    )


class CodeCheckSerializer(serializers.Serializer):
    challenge = serializers.CharField(help_text="The challenge ID returned with the code.")
    code = serializers.RegexField(r"^\d{4,8}$")


class SignInSerializer(CodeCheckSerializer):
    device_name = serializers.CharField(max_length=100, required=False, allow_blank=True)
    language = serializers.ChoiceField(choices=settings.LANGUAGES, required=False)


class AccountSerializer(serializers.ModelSerializer):
    class Meta:
        model = User
        fields = (
            "id",
            "full_name",
            "phone",
            "email",
            "preferred_language",
            "deletion_requested_at",
            "created_at",
        )
        read_only_fields = ("id", "phone", "email", "deletion_requested_at", "created_at")

    def validate_full_name(self, full_name):
        full_name = full_name.strip()
        if not full_name:
            raise serializers.ValidationError(_("Enter your name."), code="blank")
        return full_name


class DeviceSerializer(serializers.ModelSerializer):
    id = serializers.UUIDField(source="device_id", read_only=True)
    signed_in_at = serializers.DateTimeField(source="created", read_only=True)
    last_active_at = serializers.SerializerMethodField()
    current = serializers.SerializerMethodField()

    class Meta:
        model = DeviceToken
        fields = ("id", "device_name", "signed_in_at", "last_active_at", "current")

    def get_last_active_at(self, device):
        # Each use pushes the expiry TOKEN_TTL ahead (at most hourly), so this is when the
        # device last used the API, within an hour, without writing on every request.
        if device.expiry is None:
            return None
        return serializers.DateTimeField().to_representation(
            device.expiry - knox_settings.TOKEN_TTL
        )

    def get_current(self, device):
        return device.pk == getattr(self.context["request"].auth, "pk", None)


class PushSettingsSerializer(serializers.ModelSerializer):
    """What the app reports about notifications on this device."""

    address = serializers.CharField(
        source="push_address", max_length=255, allow_blank=True, required=False
    )
    notifications_on = serializers.BooleanField()
    essential_on = serializers.BooleanField()

    class Meta:
        model = DeviceToken
        fields = ("address", "notifications_on", "essential_on")


class AppVersionSerializer(serializers.Serializer):
    """The phone app's version: its name ("0.2.0") and build number (Android's versionCode),
    which is what the minimum version compares."""

    platform = serializers.ChoiceField(choices=AppPlatform.choices)
    version = serializers.CharField(max_length=32)
    build = serializers.IntegerField(min_value=0)
