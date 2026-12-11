"""Buildings, their floors and units, and their photos. Buildings, floors and units are
kept offline in the app; photos are uploaded online only and listed offline."""

import uuid

from django.conf import settings
from django.db import models
from django.db.models import Q

from core.models import BaseModel
from organisations.models import OrganisationOwnedModel
from properties.unit_types import UnitType


class Building(OrganisationOwnedModel):
    """A property: an apartment block, a compound, a market, or a single house (a building
    with one unit). One building can mix flats and shops.

    Its location is a street address or a well-known building name ("CHIC building"),
    coordinates, or both: many people do not know their coordinates. Map search (step 26)
    uses the spatial index on the coordinates created in migration 0002.
    """

    name = models.CharField(max_length=150)
    address = models.CharField(max_length=200, blank=True)
    landmark = models.CharField(max_length=300, blank=True)
    latitude = models.DecimalField(max_digits=8, decimal_places=6, null=True, blank=True)
    longitude = models.DecimalField(max_digits=9, decimal_places=6, null=True, blank=True)
    # Hidden from lists but kept with its history; restoring clears it.
    archived_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        constraints = (
            models.CheckConstraint(
                condition=Q(latitude__isnull=True, longitude__isnull=True)
                | Q(latitude__isnull=False, longitude__isnull=False),
                name="building_coordinates_in_pairs",
            ),
            models.CheckConstraint(
                condition=Q(latitude__isnull=True)
                | Q(latitude__gte=-90, latitude__lte=90, longitude__gte=-180, longitude__lte=180),
                name="building_coordinates_in_range",
            ),
            models.CheckConstraint(
                condition=~Q(address="") | Q(latitude__isnull=False),
                name="building_address_or_coordinates",
            ),
        )

    def __str__(self):
        return self.name


class Floor(OrganisationOwnedModel):
    """A level of a building: 0 is the ground floor, negative levels are basements."""

    building = models.ForeignKey(Building, on_delete=models.CASCADE, related_name="floors")
    name = models.CharField(max_length=50)
    level = models.SmallIntegerField()

    class Meta:
        ordering = ("level",)
        constraints = (
            models.UniqueConstraint(fields=("building", "level"), name="floor_one_per_level"),
        )

    def __str__(self):
        return f"{self.name} ({self.building})"


class Unit(OrganisationOwnedModel):
    """What is let: a flat, a room, a shop, a stall... Which of the type fields apply
    depends on its type (properties.unit_types); the others stay empty."""

    building = models.ForeignKey(Building, on_delete=models.CASCADE, related_name="units")
    # Optional: many buildings are not described floor by floor.
    floor = models.ForeignKey(
        Floor, on_delete=models.SET_NULL, null=True, blank=True, related_name="units"
    )
    name = models.CharField(max_length=50)
    unit_type = models.CharField(max_length=16, choices=UnitType.choices)
    size_m2 = models.DecimalField(max_digits=8, decimal_places=2, null=True, blank=True)
    bedrooms = models.PositiveSmallIntegerField(null=True, blank=True)
    bathrooms = models.PositiveSmallIntegerField(null=True, blank=True)
    furnished = models.BooleanField(null=True, blank=True)
    private_bathroom = models.BooleanField(null=True, blank=True)
    street_facing = models.BooleanField(null=True, blank=True)
    covered = models.BooleanField(null=True, blank=True)
    notes = models.CharField(max_length=1000, blank=True)
    archived_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        constraints = (
            models.UniqueConstraint(fields=("building", "name"), name="unit_name_per_building"),
            models.CheckConstraint(
                condition=Q(size_m2__isnull=True) | Q(size_m2__gt=0), name="unit_size_positive"
            ),
        )

    def __str__(self):
        return f"{self.name} ({self.building})"


def _photo_path(photo, filename):
    # Random names: the uploaded file name is never kept.
    return f"property-photos/{photo.organisation_id}/{uuid.uuid4().hex}.jpg"


class PropertyPhoto(OrganisationOwnedModel):
    """A photo of a building or of a unit, stored re-encoded without its metadata (no GPS
    position) in two sizes. Only members of the organisation can fetch the files."""

    building = models.ForeignKey(
        Building, on_delete=models.CASCADE, null=True, blank=True, related_name="photos"
    )
    unit = models.ForeignKey(
        Unit, on_delete=models.CASCADE, null=True, blank=True, related_name="photos"
    )
    image = models.FileField(upload_to=_photo_path)
    thumbnail = models.FileField(upload_to=_photo_path)
    width = models.PositiveIntegerField()
    height = models.PositiveIntegerField()
    position = models.PositiveSmallIntegerField(default=0)
    uploaded_by = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True, related_name="+"
    )

    class Meta:
        ordering = ("position", "created_at")
        constraints = (
            models.CheckConstraint(
                condition=Q(building__isnull=False, unit__isnull=True)
                | Q(building__isnull=True, unit__isnull=False),
                name="photo_of_a_building_or_a_unit",
            ),
        )

    def __str__(self):
        return f"Photo of {self.unit or self.building}"


class AddressLookup(BaseModel):
    """One "Find" of an address or building name. Online only: not kept on phones.

    Rows serve as the cache of answers (properties.address_lookup), the count for each
    person's hourly limit, and the time of the last call to the provider.
    """

    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="+")
    # The search as typed, trimmed and lower-cased, with the country and language it ran in.
    query_key = models.CharField(max_length=300)
    results = models.JSONField(default=list)
    # False when the answer came from an earlier, identical search.
    from_provider = models.BooleanField(default=True)

    class Meta:
        indexes = (
            models.Index(fields=("query_key", "created_at"), name="address_lookup_by_query"),
            models.Index(fields=("user", "created_at"), name="address_lookup_by_user"),
        )

    def __str__(self):
        return self.query_key
