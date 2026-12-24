"""What the platform records about itself for the console: errors and crashes, how long API
requests take, scheduled job runs and backups. Server only, never synced.

Written over the separate monitoring connection (monitoring.recording), so a record survives
the rollback of the request or job that failed. Records written there hold people as plain
IDs: that connection cannot see an account created in the unfinished transaction that failed.
"""

from django.conf import settings
from django.contrib.postgres.fields import ArrayField
from django.db import models

from core.models import BaseModel


class Source(models.TextChoices):
    SERVER = "server", "Server"
    ANDROID = "android", "Android app"
    IOS = "ios", "iOS app"
    WEB = "web", "Web console"


class ErrorGroup(BaseModel):
    """Every occurrence of one error: the same kind at the same place in the code. Followed
    until someone marks it resolved; it opens again if it happens after that ("came back")."""

    class Status(models.TextChoices):
        OPEN = "open", "Open"
        RESOLVED = "resolved", "Resolved"

    source = models.CharField(max_length=16, choices=Source.choices)
    fingerprint = models.CharField(max_length=64)
    kind = models.CharField(max_length=200)
    # The latest occurrence's message, without phone numbers or emails.
    title = models.CharField(max_length=300, blank=True)
    # Where in our own code it happened: "file:line in function".
    location = models.CharField(max_length=300, blank=True)
    first_seen_at = models.DateTimeField()
    last_seen_at = models.DateTimeField()
    occurrences = models.PositiveIntegerField(default=1)
    status = models.CharField(max_length=16, choices=Status.choices, default=Status.OPEN)
    resolved_at = models.DateTimeField(null=True, blank=True)
    resolved_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name="+",
    )
    came_back_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        constraints = (
            models.UniqueConstraint(
                fields=("source", "fingerprint"), name="error_group_per_fingerprint"
            ),
        )
        indexes = (models.Index(fields=("status", "-last_seen_at"), name="error_group_by_status"),)

    def __str__(self):
        return f"{self.kind} ({self.get_source_display()})"


class ErrorEvent(BaseModel):
    """One occurrence of an error. Messages and stack traces are stored without phone numbers
    or emails; request bodies are never stored."""

    group = models.ForeignKey(ErrorGroup, on_delete=models.CASCADE, related_name="events")
    occurred_at = models.DateTimeField()
    message = models.TextField(blank=True)
    stack = models.TextField(blank=True)
    request_id = models.CharField(max_length=64, blank=True)
    # "GET /api/v1/buildings/<pk>", or "job run_billing".
    endpoint = models.CharField(max_length=200, blank=True)
    app_version = models.CharField(max_length=32, blank=True)
    app_build = models.PositiveIntegerField(null=True, blank=True)
    user_id = models.UUIDField(null=True, blank=True)

    class Meta:
        indexes = (
            models.Index(fields=("group", "-occurred_at"), name="error_event_by_group"),
            models.Index(fields=("occurred_at",), name="error_event_by_time"),
        )

    def __str__(self):
        return f"{self.group} at {self.occurred_at:%Y-%m-%d %H:%M}"


class EndpointHour(models.Model):
    """How one API endpoint answered during one hour. `bands` counts its requests per time
    band (monitoring.timings.TIME_BANDS_MS), from which the 50th and 95th percentiles are
    estimated without keeping every request."""

    hour = models.DateTimeField()
    method = models.CharField(max_length=8)
    route = models.CharField(max_length=200)
    requests = models.PositiveIntegerField(default=0)
    total_ms = models.BigIntegerField(default=0)
    max_ms = models.PositiveIntegerField(default=0)
    server_errors = models.PositiveIntegerField(default=0)
    bands = ArrayField(models.PositiveIntegerField())

    class Meta:
        constraints = (
            models.UniqueConstraint(
                fields=("hour", "method", "route"), name="endpoint_hour_per_route"
            ),
        )
        indexes = (models.Index(fields=("-hour",), name="endpoint_hour_by_hour"),)

    def __str__(self):
        return f"{self.method} {self.route} at {self.hour:%Y-%m-%d %H}:00"


class SlowRequest(BaseModel):
    """An API request that took a second or more, kept with its request ID so it can be
    found in the server log."""

    occurred_at = models.DateTimeField()
    method = models.CharField(max_length=8)
    route = models.CharField(max_length=200)
    status = models.PositiveSmallIntegerField()
    duration_ms = models.PositiveIntegerField()
    request_id = models.CharField(max_length=64, blank=True)
    user_id = models.UUIDField(null=True, blank=True)

    class Meta:
        indexes = (models.Index(fields=("-occurred_at",), name="slow_request_by_time"),)

    def __str__(self):
        return f"{self.method} {self.route} {self.duration_ms} ms"


class JobStatus(models.TextChoices):
    RUNNING = "running", "Running"
    OK = "ok", "Finished"
    FAILED = "failed", "Failed"


class JobState(models.Model):
    """The latest run of one scheduled command (monitoring.jobs.JOBS)."""

    name = models.CharField(max_length=64, primary_key=True)
    last_started_at = models.DateTimeField(null=True, blank=True)
    last_finished_at = models.DateTimeField(null=True, blank=True)
    last_status = models.CharField(max_length=16, choices=JobStatus.choices, blank=True)
    last_summary = models.CharField(max_length=300, blank=True)
    last_error = models.CharField(max_length=300, blank=True)
    failures_in_a_row = models.PositiveIntegerField(default=0)

    def __str__(self):
        return self.name


class JobRun(BaseModel):
    """One finished run of a scheduled command. Commands running every few minutes keep
    only their failed runs here."""

    job = models.CharField(max_length=64)
    started_at = models.DateTimeField()
    finished_at = models.DateTimeField()
    status = models.CharField(max_length=16, choices=JobStatus.choices)
    summary = models.CharField(max_length=300, blank=True)
    error = models.CharField(max_length=300, blank=True)

    class Meta:
        indexes = (models.Index(fields=("job", "-started_at"), name="job_run_by_job"),)

    def __str__(self):
        return f"{self.job} at {self.started_at:%Y-%m-%d %H:%M}"


class BackupRun(BaseModel):
    """A database backup, reported by the backup script through `record_backup`."""

    finished_at = models.DateTimeField()
    succeeded = models.BooleanField()
    size_bytes = models.BigIntegerField(null=True, blank=True)
    note = models.CharField(max_length=200, blank=True)

    class Meta:
        indexes = (models.Index(fields=("-finished_at",), name="backup_by_time"),)

    def __str__(self):
        return f"Backup at {self.finished_at:%Y-%m-%d %H:%M}"
