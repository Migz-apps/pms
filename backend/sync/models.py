import json

from django.conf import settings
from django.core.serializers.json import DjangoJSONEncoder
from django.db import models
from django.db.models.functions import Now

from accounts.encryption import EncryptedTextField
from core.db import UUIDv7
from core.models import BaseModel


class SyncTrackedModel(models.Model):
    """Rows the app keeps offline copies of. Both fields are maintained by database triggers
    (see sync.triggers), never by Python code:

    - sync_version: ID of the transaction that last wrote the row, so a pull can ask for
      everything written by transactions that finished since its last cursor.
    - field_changed_at: {column: time in ms of the edit that last changed it}, used to decide
      which edit is newer when an offline change arrives.

    Every concrete subclass needs the triggers attached in a migration; a test checks it.
    """

    sync_version = models.BigIntegerField(null=True, editable=False, db_index=True)
    field_changed_at = models.JSONField(default=dict, editable=False)

    class Meta:
        abstract = True


class SyncTombstone(models.Model):
    """A deleted row, so phones remove their copy. Written by a database trigger."""

    id = models.UUIDField(primary_key=True, db_default=UUIDv7(), editable=False)
    entity = models.CharField(max_length=64)
    record_id = models.CharField(max_length=64)
    organisation_id = models.UUIDField(null=True, blank=True)
    sync_version = models.BigIntegerField()
    deleted_at = models.DateTimeField(db_default=Now())

    class Meta:
        indexes = (
            models.Index(
                fields=("organisation_id", "sync_version"), name="tombstone_by_organisation"
            ),
            models.Index(fields=("sync_version",), name="tombstone_by_version"),
        )

    def __str__(self):
        return f"{self.entity}:{self.record_id}"


class ChangeEvent(BaseModel):
    """A change the people involved should hear about. Delivered by notifications (step 11)."""

    class Kind(models.TextChoices):
        CREATED = "created", "Created"
        UPDATED = "updated", "Updated"
        DELETED = "deleted", "Deleted"
        # An offline edit that lost to a newer change: only its author is told.
        REJECTED = "rejected", "Rejected"

    organisation_id = models.UUIDField(null=True, blank=True)
    actor_id = models.UUIDField(null=True, blank=True)
    entity = models.CharField(max_length=64)
    record_id = models.CharField(max_length=64)
    kind = models.CharField(max_length=16, choices=Kind.choices)
    fields = models.JSONField(default=list, help_text="Names of the fields concerned.")
    recipients = models.ManyToManyField(
        settings.AUTH_USER_MODEL, through="ChangeEventRecipient", related_name="+"
    )

    def __str__(self):
        return f"{self.entity}:{self.record_id} {self.kind}"


class ChangeEventRecipient(models.Model):
    event = models.ForeignKey(ChangeEvent, on_delete=models.CASCADE)
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE)
    delivered_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        constraints = (
            models.UniqueConstraint(fields=("event", "user"), name="change_event_recipient_once"),
        )

    def __str__(self):
        return f"{self.event} -> {self.user_id}"


def _json(values):
    return json.dumps(values, cls=DjangoJSONEncoder, sort_keys=True)


class RefusedChange(BaseModel):
    """What the author of a refused offline edit had typed, so they can see it and apply it
    again. Encrypted, since it may hold personal details such as a tenant's phone number;
    readable only by the author (in their notification) and by the platform team. Erased
    after the same 50 days as sync change IDs (purge_idempotency_keys) and with the account.
    """

    event = models.OneToOneField(ChangeEvent, on_delete=models.CASCADE, related_name="refused")
    author = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="+")
    values_text = EncryptedTextField(help_text="The refused fields and their values, as JSON.")
    # What the server had for those fields then: the starting values for applying them again.
    server_values_text = EncryptedTextField(default="{}")

    @property
    def values(self):
        return json.loads(self.values_text)

    @values.setter
    def values(self, values):
        self.values_text = _json(values)

    @property
    def server_values(self):
        return json.loads(self.server_values_text)

    @server_values.setter
    def server_values(self, values):
        self.server_values_text = _json(values)

    def __str__(self):
        return f"Refused {self.event}"
