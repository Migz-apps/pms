from django.conf import settings
from django.core.serializers.json import DjangoJSONEncoder
from django.db import models

from core.db import UUIDv7


class BaseModel(models.Model):
    """Fields shared by the platform's records (reference data such as countries is keyed
    by its standard code instead).

    IDs are always assigned by the database, never taken from clients: records created
    offline in the app get their real ID when they reach the server.
    """

    id = models.UUIDField(primary_key=True, db_default=UUIDv7(), editable=False)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        abstract = True


class IdempotencyRecord(BaseModel):
    """A request sent with an Idempotency-Key header and the response it got, so a retry
    (for example after a dropped connection) gets the same response instead of acting twice."""

    class State(models.TextChoices):
        IN_PROGRESS = "in_progress", "In progress"
        COMPLETED = "completed", "Completed"

    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="+")
    key = models.CharField(max_length=255)
    # Hash of the method, path and body: the same key with a different request is refused.
    fingerprint = models.CharField(max_length=64)
    state = models.CharField(max_length=16, choices=State.choices)
    response_status = models.PositiveSmallIntegerField(null=True, blank=True)
    response_body = models.JSONField(null=True, blank=True, encoder=DjangoJSONEncoder)
    expires_at = models.DateTimeField()

    class Meta:
        constraints = (
            models.UniqueConstraint(fields=("user", "key"), name="idempotency_key_per_user"),
        )
        indexes = (models.Index(fields=("expires_at",), name="idempotency_by_expiry"),)

    def __str__(self):
        return f"{self.key} ({self.get_state_display()})"
