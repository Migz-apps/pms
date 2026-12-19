from django.conf import settings
from django.core.serializers.json import DjangoJSONEncoder
from django.db import models

from core.models import BaseModel
from notifications.kinds import Kind
from organisations.models import Organisation
from properties.models import Building
from sync.models import ChangeEvent, SyncTrackedModel


class Notification(SyncTrackedModel, BaseModel):
    """One piece of news for one person: their inbox, kept on their phones by sync.

    Made by the server only (notifications.services.notify). The phone writes the text from
    `kind` and `values` in its own language; `values` never holds a phone number or email.
    """

    recipient = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="notifications"
    )
    # The landlord it concerns, if any (a tenant may rent from several).
    organisation_id = models.UUIDField(null=True, blank=True)
    kind = models.CharField(max_length=32, choices=Kind.choices)
    values = models.JSONField(default=dict, encoder=DjangoJSONEncoder)
    # The record a tap opens, as phones name it (sync entity and ID).
    target_entity = models.CharField(max_length=32, blank=True)
    target_id = models.CharField(max_length=64, blank=True)
    event = models.ForeignKey(
        ChangeEvent, on_delete=models.SET_NULL, null=True, blank=True, related_name="+"
    )
    # Reminders made by a daily run carry a key, so running it again sends nothing twice.
    dedupe_key = models.CharField(max_length=120, blank=True)
    read_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        constraints = (
            models.UniqueConstraint(
                fields=("recipient", "dedupe_key"),
                condition=~models.Q(dedupe_key=""),
                name="notification_sent_once",
            ),
        )
        indexes = (
            models.Index(fields=("recipient", "sync_version"), name="notification_by_recipient"),
            models.Index(fields=("kind", "target_id"), name="notification_by_target"),
        )

    def __str__(self):
        return f"{self.kind} -> {self.recipient_id}"


class NotificationDelivery(BaseModel):
    """How a notification reached its recipient on one channel. Server only, so recording a
    delivery never sends the notification to phones again.

    The inbox is delivered when the phone's next sync confirms it received it; a push is
    sent when Google accepted it. SMS and WhatsApp are added as further channels."""

    class Channel(models.TextChoices):
        INBOX = "inbox", "Inbox"
        PUSH = "push", "Push"

    class State(models.TextChoices):
        PENDING = "pending", "Pending"
        SENT = "sent", "Sent"
        DELIVERED = "delivered", "Delivered"
        NO_DEVICE = "no_device", "No device to send to"
        FAILED = "failed", "Failed"
        EXPIRED = "expired", "Too old to send"

    notification = models.ForeignKey(
        Notification, on_delete=models.CASCADE, related_name="deliveries"
    )
    channel = models.CharField(max_length=16, choices=Channel.choices)
    state = models.CharField(max_length=16, choices=State.choices, default=State.PENDING)
    attempts = models.PositiveSmallIntegerField(default=0)
    next_attempt_at = models.DateTimeField(null=True, blank=True)
    # When it was sent (push) or delivered (inbox).
    done_at = models.DateTimeField(null=True, blank=True)
    last_error = models.CharField(max_length=200, blank=True)

    class Meta:
        constraints = (
            models.UniqueConstraint(
                fields=("notification", "channel"), name="notification_delivery_per_channel"
            ),
        )
        indexes = (
            models.Index(fields=("channel", "state", "next_attempt_at"), name="delivery_due"),
        )

    def __str__(self):
        return f"{self.notification_id} {self.channel}: {self.state}"


class Announcement(BaseModel):
    """A message from a landlord to the tenants of one building or all their buildings.
    Sent once; never edited or withdrawn (a correction is a new announcement)."""

    organisation = models.ForeignKey(
        Organisation, on_delete=models.CASCADE, related_name="announcements"
    )
    all_buildings = models.BooleanField(default=False)
    building = models.ForeignKey(
        Building, on_delete=models.SET_NULL, null=True, blank=True, related_name="announcements"
    )
    # Kept as sent, so the history reads the same after a building is renamed or deleted.
    building_name = models.CharField(max_length=150, blank=True)
    title = models.CharField(max_length=100)
    body = models.CharField(max_length=1000)
    sent_by = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True, related_name="+"
    )
    recipient_count = models.PositiveIntegerField(default=0)

    def __str__(self):
        return self.title
