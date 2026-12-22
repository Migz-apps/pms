"""Repairs: what is broken, where, how urgent, who fixes it and how it went. Repairs and
their history are kept offline in the app for members; tenants reach theirs online. Photos
are uploaded online only and listed offline."""

import uuid

from django.conf import settings
from django.db import models
from django.db.models import Q

from accounts.encryption import EncryptedTextField
from accounts.models import E164_PHONE
from organisations.models import OrganisationOwnedModel
from properties.models import Building, Unit
from tenancies.models import Lease

MIN_RATING = 1
MAX_RATING = 5


class Category(models.TextChoices):
    WATER = "water", "Water and plumbing"
    ELECTRICITY = "electricity", "Electricity"
    APPLIANCES = "appliances", "Appliances"
    OPENINGS = "openings", "Doors, windows and locks"
    STRUCTURE = "structure", "Walls, roof and floors"
    PESTS = "pests", "Pests"
    CLEANING = "cleaning", "Cleaning and waste"
    SECURITY = "security", "Security"
    OTHER = "other", "Other"


class Urgency(models.TextChoices):
    # Danger, flooding, no water or power, or the place cannot be locked.
    EMERGENCY = "emergency", "Emergency"
    # Within a few days.
    URGENT = "urgent", "Urgent"
    NORMAL = "normal", "Normal"


class Status(models.TextChoices):
    REPORTED = "reported", "Reported"
    ASSIGNED = "assigned", "Assigned"
    IN_PROGRESS = "in_progress", "In progress"
    DONE = "done", "Done"
    CONFIRMED = "confirmed", "Confirmed by the tenant"
    CANCELLED = "cancelled", "Cancelled"


def _person(**options):
    return models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.PROTECT, related_name="+", **options
    )


class RepairRequest(OrganisationOwnedModel):
    """A problem to fix in a unit or in a building's common areas. Its status and who fixes
    it change only through actions (RepairUpdate), checked by maintenance.workflow."""

    building = models.ForeignKey(Building, on_delete=models.PROTECT, related_name="repairs")
    # None: the building's common areas (stairs, gate, water tank...).
    unit = models.ForeignKey(
        Unit, on_delete=models.PROTECT, null=True, blank=True, related_name="repairs"
    )
    # The lease running in the unit when it was reported: its tenant follows the repair.
    lease = models.ForeignKey(
        Lease, on_delete=models.PROTECT, null=True, blank=True, related_name="repairs"
    )
    reported_by = _person()
    category = models.CharField(max_length=16, choices=Category.choices)
    urgency = models.CharField(max_length=16, choices=Urgency.choices, default=Urgency.NORMAL)
    description = models.CharField(max_length=2000)
    # Whether someone may come in while the tenant is away, and when best to visit.
    may_enter = models.BooleanField(null=True, blank=True)
    visit_times = models.CharField(max_length=200, blank=True)
    status = models.CharField(max_length=16, choices=Status.choices, default=Status.REPORTED)
    # A member of the organisation, or a worker from outside named here (no account).
    assignee = _person(null=True, blank=True)
    worker_name = models.CharField(max_length=150, blank=True)
    # Never sent to tenants.
    worker_phone = EncryptedTextField(null=True, blank=True, validators=[E164_PHONE])
    rating = models.PositiveSmallIntegerField(null=True, blank=True)
    rating_comment = models.CharField(max_length=500, blank=True)

    class Meta:
        constraints = (
            models.CheckConstraint(
                condition=Q(assignee__isnull=True) | Q(worker_name=""), name="repair_one_assignee"
            ),
            models.CheckConstraint(
                condition=Q(rating__isnull=True)
                | Q(rating__gte=MIN_RATING, rating__lte=MAX_RATING),
                name="repair_rating_in_range",
            ),
            models.CheckConstraint(
                condition=Q(unit__isnull=False) | Q(lease__isnull=True),
                name="repair_lease_needs_a_unit",
            ),
        )
        indexes = (models.Index(fields=("organisation", "status"), name="repair_by_status"),)

    def __str__(self):
        return f"{self.get_category_display()} at {self.unit or self.building}"


class RepairUpdate(OrganisationOwnedModel):
    """One step in a repair's history: who did what and when. Never changed or deleted (the
    database refuses it, see migration 0002)."""

    class Kind(models.TextChoices):
        REPORTED = "reported", "Reported"
        CHANGED = "changed", "Details changed"
        ASSIGNED = "assigned", "Assigned"
        STARTED = "started", "Work started"
        DONE = "done", "Marked done"
        CONFIRMED = "confirmed", "Confirmed by the tenant"
        NOT_FIXED = "not_fixed", "Not fixed, says the tenant"
        CANCELLED = "cancelled", "Cancelled"
        NOTE = "note", "Note"

    repair = models.ForeignKey(RepairRequest, on_delete=models.PROTECT, related_name="updates")
    kind = models.CharField(max_length=16, choices=Kind.choices)
    note = models.CharField(max_length=1000, blank=True)
    # For "changed": {"field": [before, after]}.
    changes = models.JSONField(default=dict, blank=True)
    # For "assigned": who fixes it from now on.
    assignee = _person(null=True, blank=True)
    worker_name = models.CharField(max_length=150, blank=True)
    # For "confirmed": the tenant's rating, if they gave one.
    rating = models.PositiveSmallIntegerField(null=True, blank=True)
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
                name="repair_update_recorded_once",
            ),
        )

    def __str__(self):
        return f"{self.get_kind_display()} ({self.repair})"


def _photo_path(photo, filename):
    # Random names: the uploaded file name is never kept.
    return f"repair-photos/{photo.organisation_id}/{uuid.uuid4().hex}.jpg"


class RepairPhoto(OrganisationOwnedModel):
    """A photo of the problem or of the work done, stored re-encoded without its metadata in
    two sizes. Only the people who see the repair can fetch the files."""

    class Stage(models.TextChoices):
        REPORTED = "reported", "The problem"
        DONE = "done", "The work done"

    repair = models.ForeignKey(RepairRequest, on_delete=models.CASCADE, related_name="photos")
    stage = models.CharField(max_length=16, choices=Stage.choices)
    image = models.FileField(upload_to=_photo_path)
    thumbnail = models.FileField(upload_to=_photo_path)
    width = models.PositiveIntegerField()
    height = models.PositiveIntegerField()
    position = models.PositiveSmallIntegerField(default=0)
    uploaded_by = _person()

    class Meta:
        ordering = ("position", "created_at")

    def __str__(self):
        return f"Photo of {self.repair}"
