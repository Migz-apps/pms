"""The inbox on phones: each person receives only their own notifications. Marking one as
read works offline; nothing else can be changed. Registered in sync.handlers."""

from django.utils import timezone
from rest_framework import serializers

from notifications.models import Notification
from notifications.serializers import NotificationSerializer
from sync.handler_base import Handler


class NotificationHandler(Handler):
    entity = "notifications"
    serializer_class = NotificationSerializer
    editable = frozenset({"read_at"})

    def queryset(self, user, organisation_ids):
        return Notification.objects.filter(recipient=user).select_related("event__refused")

    def update(self, request, instance, values):
        # Read stays read: a later "unread" from another phone does not undo it.
        if instance.read_at is None and values.get("read_at"):
            read_at = serializers.DateTimeField().to_internal_value(values["read_at"])
            instance.read_at = min(read_at, timezone.now())
            instance.save(update_fields=["read_at", "updated_at"])
        return instance
