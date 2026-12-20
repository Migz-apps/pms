from django.utils.translation import gettext_lazy as _
from rest_framework import serializers

from notifications.kinds import CATEGORY_OF
from notifications.models import Announcement, Notification
from properties.models import Building


class NotificationSerializer(serializers.ModelSerializer):
    """A notification as phones keep it. Only its recipient ever receives it."""

    category = serializers.SerializerMethodField()
    organisation = serializers.UUIDField(source="organisation_id", read_only=True)
    refused = serializers.SerializerMethodField()

    class Meta:
        model = Notification
        fields = (
            "id",
            "kind",
            "category",
            "organisation",
            "values",
            "target_entity",
            "target_id",
            "refused",
            "created_at",
            "read_at",
        )
        read_only_fields = tuple(name for name in fields if name != "read_at")

    def get_category(self, notification):
        return CATEGORY_OF[notification.kind]

    def get_refused(self, notification):
        """For a refused offline change, while it is kept (50 days): what the recipient had
        typed and what the server had then. Recipient and author are the same person
        (notifications.rules)."""
        refused = getattr(notification.event, "refused", None) if notification.event else None
        if refused is None:
            return None
        return {"typed": refused.values, "server": refused.server_values}


def _required_text(value, field):
    value = value.strip()
    if not value:
        raise serializers.ValidationError({field: _("This field may not be blank.")}, code="blank")
    return value


class AnnouncementSerializer(serializers.ModelSerializer):
    """Without a building, the announcement goes to the tenants of every building."""

    building = serializers.PrimaryKeyRelatedField(
        queryset=Building.objects.none(), allow_null=True, required=False
    )

    class Meta:
        model = Announcement
        fields = (
            "id",
            "building",
            "all_buildings",
            "building_name",
            "title",
            "body",
            "recipient_count",
            "created_at",
        )
        read_only_fields = ("all_buildings", "building_name", "recipient_count", "created_at")

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        organisation = self.context.get("organisation")
        if organisation is not None:
            self.fields["building"].queryset = Building.objects.filter(
                organisation=organisation, archived_at__isnull=True
            )

    def validate_title(self, value):
        return _required_text(value, "title")

    def validate_body(self, value):
        return _required_text(value, "body")
