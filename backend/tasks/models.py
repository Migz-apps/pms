"""Tasks: jobs owners and managers give a member of their team (cleaning the stairs,
checking the water tank), with a due date and photos showing the work was done. Tasks and
their history are kept offline in the app; photos are uploaded online only."""

import uuid

from django.conf import settings
from django.db import models
from django.db.models import Q

from organisations.models import OrganisationOwnedModel
from properties.models import Building, Unit


class Status(models.TextChoices):
    OPEN = "open", "Open"
    DONE = "done", "Done"
    CANCELLED = "cancelled", "Cancelled"


def _person(**options):
    return models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.PROTECT, related_name="+", **options
    )


class Task(OrganisationOwnedModel):
    """A job in a building, or in one of its units. Its status changes only through actions
    (TaskUpdate), checked by tasks.workflow."""

    building = models.ForeignKey(Building, on_delete=models.PROTECT, related_name="tasks")
    unit = models.ForeignKey(
        Unit, on_delete=models.PROTECT, null=True, blank=True, related_name="tasks"
    )
    title = models.CharField(max_length=150)
    details = models.CharField(max_length=2000, blank=True)
    # A member of the organisation.
    assignee = _person()
    due_on = models.DateField(null=True, blank=True)
    # Done needs at least one photo of the work.
    photo_needed = models.BooleanField(default=True)
    status = models.CharField(max_length=16, choices=Status.choices, default=Status.OPEN)
    created_by = _person()

    class Meta:
        indexes = (
            models.Index(fields=("organisation", "status"), name="task_by_status"),
            models.Index(fields=("status", "due_on"), name="task_by_due_date"),
        )

    def __str__(self):
        return self.title


class TaskUpdate(OrganisationOwnedModel):
    """One step in a task's history. Never changed or deleted (the database refuses it, see
    migration 0002)."""

    class Kind(models.TextChoices):
        CREATED = "created", "Given"
        CHANGED = "changed", "Details changed"
        DONE = "done", "Marked done"
        REOPENED = "reopened", "Reopened"
        CANCELLED = "cancelled", "Cancelled"

    task = models.ForeignKey(Task, on_delete=models.PROTECT, related_name="updates")
    kind = models.CharField(max_length=16, choices=Kind.choices)
    note = models.CharField(max_length=1000, blank=True)
    # For "changed": {"field": [before, after]}.
    changes = models.JSONField(default=dict, blank=True)
    # For "created", and "changed" to someone else: who does it from now on.
    assignee = _person(null=True, blank=True)
    by = _person()
    # The ID the phone gave an action made offline: sent again, it is never applied twice.
    client_id = models.CharField(  # noqa: DJ001
        max_length=64, null=True, blank=True, editable=False
    )

    class Meta:
        ordering = ("created_at",)
        constraints = (
            models.UniqueConstraint(
                fields=("organisation", "client_id"),
                condition=Q(client_id__isnull=False),
                name="task_update_recorded_once",
            ),
        )

    def __str__(self):
        return f"{self.get_kind_display()} ({self.task})"


def _photo_path(photo, filename):
    # Random names: the uploaded file name is never kept.
    return f"task-photos/{photo.organisation_id}/{uuid.uuid4().hex}.jpg"


class TaskPhoto(OrganisationOwnedModel):
    """A photo of the work, stored re-encoded without its metadata in two sizes. Only the
    people who see the task can fetch the files."""

    task = models.ForeignKey(Task, on_delete=models.CASCADE, related_name="photos")
    image = models.FileField(upload_to=_photo_path)
    thumbnail = models.FileField(upload_to=_photo_path)
    width = models.PositiveIntegerField()
    height = models.PositiveIntegerField()
    position = models.PositiveSmallIntegerField(default=0)
    uploaded_by = _person()

    class Meta:
        ordering = ("position", "created_at")

    def __str__(self):
        return f"Photo of {self.task}"
