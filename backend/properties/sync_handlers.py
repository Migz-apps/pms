"""Offline changes to buildings, floors and units, and the list of photos (uploaded online
only). Registered in sync.handlers."""

from organisations.buildings import in_my_buildings
from organisations.scoping import find_membership
from properties import services
from properties.models import Building, Floor, PropertyPhoto, Unit
from properties.serializers import (
    BuildingSerializer,
    FloorSerializer,
    PropertyPhotoSerializer,
    UnitSerializer,
)
from sync.handler_base import Handler, organisation_id_from

UNIT_FIELDS = frozenset(
    {
        "floor",
        "name",
        "unit_type",
        "size_m2",
        "bedrooms",
        "bathrooms",
        "furnished",
        "private_bathroom",
        "street_facing",
        "covered",
        "notes",
    }
)


class OrganisationRecordsHandler(Handler):
    """Reads the `model` records of the user's organisations; staff only those of the
    buildings they work in."""

    model = None
    # How the records lead to their building (organisations.buildings).
    building_paths = ()

    def queryset(self, user, organisation_ids):
        return self.model.objects.filter(organisation_id__in=organisation_ids).filter(
            in_my_buildings(user, organisation_ids, *self.building_paths)
        )


class PropertyRecordHandler(OrganisationRecordsHandler):
    """Records that can also be created, edited and deleted offline."""

    def _serializer(self, request, organisation, **kwargs):
        return self.serializer_class(
            context={"request": request, "organisation": organisation}, **kwargs
        )

    def create(self, request, values, organisation_id):
        actor = find_membership(request.user, organisation_id_from(organisation_id))
        serializer = self._serializer(request, actor.organisation, data=values)
        serializer.is_valid(raise_exception=True)
        return services.create(request, actor, serializer)

    def update(self, request, instance, values):
        actor = find_membership(request.user, instance.organisation_id)
        serializer = self._serializer(
            request, actor.organisation, instance=instance, data=values, partial=True
        )
        serializer.is_valid(raise_exception=True)
        return services.update(request, actor, serializer)

    def delete(self, request, instance):
        actor = find_membership(request.user, instance.organisation_id)
        services.delete(request, actor, instance)


class BuildingHandler(PropertyRecordHandler):
    entity = "buildings"
    model = Building
    serializer_class = BuildingSerializer
    building_paths = ("pk",)
    creatable = frozenset({"name", "address", "landmark", "latitude", "longitude"})
    editable = creatable | {"archived"}
    # Archiving applies only to the state the phone saw, never over someone else's change.
    server_wins = frozenset({"archived"})


class FloorHandler(PropertyRecordHandler):
    entity = "floors"
    model = Floor
    serializer_class = FloorSerializer
    building_paths = ("building",)
    creatable = frozenset({"building", "name", "level"})
    editable = frozenset({"name", "level"})
    references = frozenset({"building"})


class UnitHandler(PropertyRecordHandler):
    entity = "units"
    model = Unit
    serializer_class = UnitSerializer
    building_paths = ("building",)
    creatable = UNIT_FIELDS | {"building"}
    editable = UNIT_FIELDS | {"archived"}
    server_wins = frozenset({"archived"})
    references = frozenset({"building", "floor"})


class PropertyPhotoHandler(OrganisationRecordsHandler):
    """Read only: photos are uploaded and deleted online."""

    entity = "property_photos"
    model = PropertyPhoto
    serializer_class = PropertyPhotoSerializer
    building_paths = ("building", "unit__building")
