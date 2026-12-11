import contextlib
from decimal import ROUND_HALF_UP, Decimal, InvalidOperation

from django.utils import timezone
from django.utils.translation import gettext_lazy as _
from rest_framework import serializers

from properties.models import Building, Floor, PropertyPhoto, Unit
from properties.unit_types import CATEGORIES, fields_not_used_by, required_by

SIX_PLACES = Decimal("0.000001")


class CoordinateField(serializers.DecimalField):
    """Phones report many decimals; 6 places (about 11 cm) are kept. Rounded before the
    usual checks, which would otherwise refuse the extra digits."""

    def __init__(self, max_digits, limit):
        super().__init__(
            max_digits=max_digits,
            decimal_places=6,
            min_value=-limit,
            max_value=limit,
            required=False,
            allow_null=True,
        )

    def to_internal_value(self, data):
        # Not a number: left as it is, for the usual checks to report.
        with contextlib.suppress(InvalidOperation, ValueError):
            data = Decimal(str(data).strip()).quantize(SIX_PLACES, rounding=ROUND_HALF_UP)
        return super().to_internal_value(data)


class ArchivableSerializer(serializers.ModelSerializer):
    """Archived records are hidden from lists but keep their history; `archived` sets or
    clears the archive date."""

    archived = serializers.BooleanField(required=False)

    def to_representation(self, instance):
        data = super().to_representation(instance)
        data["archived"] = instance.archived_at is not None
        return data

    def _archive(self, validated_data, instance=None):
        archived = validated_data.pop("archived", None)
        if archived is None:
            return
        was_archived = instance is not None and instance.archived_at is not None
        if archived != was_archived:
            validated_data["archived_at"] = timezone.now() if archived else None

    def create(self, validated_data):
        self._archive(validated_data)
        return super().create(validated_data)

    def update(self, instance, validated_data):
        self._archive(validated_data, instance)
        return super().update(instance, validated_data)


class OrganisationRecordsMixin:
    """Links to other records only reach records of the organisation the caller works in
    (context["organisation"])."""

    def limit_to_organisation(self, *names):
        organisation = self.context.get("organisation")
        for name in names:
            field = self.fields[name]
            field.queryset = field.queryset.model.objects.filter(organisation=organisation)


class BuildingSerializer(ArchivableSerializer):
    organisation = serializers.PrimaryKeyRelatedField(read_only=True)
    latitude = CoordinateField(8, 90)
    longitude = CoordinateField(9, 180)

    class Meta:
        model = Building
        fields = (
            "id",
            "organisation",
            "name",
            "address",
            "landmark",
            "latitude",
            "longitude",
            "archived",
            "created_at",
            "updated_at",
        )

    def validate(self, attrs):
        current = {
            name: attrs.get(name, getattr(self.instance, name, None))
            for name in ("address", "latitude", "longitude")
        }
        if (current["latitude"] is None) != (current["longitude"] is None):
            raise serializers.ValidationError(
                {"latitude": _("Give both the latitude and the longitude, or neither.")},
                code="coordinates_incomplete",
            )
        if not (current["address"] or "").strip() and current["latitude"] is None:
            raise serializers.ValidationError(
                {"address": _("Give an address or building name, or the coordinates.")},
                code="location_required",
            )
        return attrs


class FloorSerializer(OrganisationRecordsMixin, serializers.ModelSerializer):
    organisation = serializers.PrimaryKeyRelatedField(read_only=True)

    class Meta:
        model = Floor
        fields = ("id", "organisation", "building", "name", "level", "created_at", "updated_at")
        # One floor per level, checked by the database; answered as a field error below.
        validators = ()

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self.limit_to_organisation("building")
        if self.instance is not None:
            self.fields["building"].read_only = True

    def validate(self, attrs):
        building = attrs.get("building", getattr(self.instance, "building", None))
        level = attrs.get("level", getattr(self.instance, "level", None))
        taken = Floor.objects.filter(building=building, level=level)
        if self.instance is not None:
            taken = taken.exclude(pk=self.instance.pk)
        if taken.exists():
            raise serializers.ValidationError(
                {"level": _("This building already has a floor at this level.")},
                code="floor_level_taken",
            )
        return attrs


class UnitSerializer(OrganisationRecordsMixin, ArchivableSerializer):
    organisation = serializers.PrimaryKeyRelatedField(read_only=True)
    category = serializers.SerializerMethodField()

    class Meta:
        model = Unit
        fields = (
            "id",
            "organisation",
            "building",
            "floor",
            "name",
            "unit_type",
            "category",
            "size_m2",
            "bedrooms",
            "bathrooms",
            "furnished",
            "private_bathroom",
            "street_facing",
            "covered",
            "notes",
            "archived",
            "created_at",
            "updated_at",
        )
        validators = ()

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self.limit_to_organisation("building", "floor")
        if self.instance is not None:
            self.fields["building"].read_only = True

    def get_category(self, unit):
        return CATEGORIES[unit.unit_type]

    def validate(self, attrs):
        def current(name):
            return attrs.get(name, getattr(self.instance, name, None))

        building, floor, unit_type = current("building"), current("floor"), current("unit_type")
        if floor is not None and floor.building_id != building.pk:
            raise serializers.ValidationError(
                {"floor": _("This floor is in another building.")}, code="floor_not_in_building"
            )
        missing = [name for name in required_by(unit_type) if current(name) is None]
        if missing:
            raise serializers.ValidationError(
                dict.fromkeys(missing, _("This type of unit needs this field.")),
                code="required_for_unit_type",
            )
        # Fields of other unit types are cleared, for example when the type changes.
        for name in fields_not_used_by(unit_type):
            attrs[name] = None
        name = current("name")
        taken = Unit.objects.filter(building=building, name=name)
        if self.instance is not None:
            taken = taken.exclude(pk=self.instance.pk)
        if taken.exists():
            raise serializers.ValidationError(
                {"name": _("This building already has a unit with this name.")},
                code="unit_name_taken",
            )
        return attrs


class PropertyPhotoSerializer(serializers.ModelSerializer):
    """A photo's details. The image itself is fetched from its own address, for members
    only (PropertyPhotoViewSet.file)."""

    class Meta:
        model = PropertyPhoto
        fields = (
            "id",
            "organisation",
            "building",
            "unit",
            "width",
            "height",
            "position",
            "created_at",
            "updated_at",
        )
        read_only_fields = fields


class PhotoUploadSerializer(OrganisationRecordsMixin, serializers.Serializer):
    """A new photo for a building or for a unit."""

    building = serializers.PrimaryKeyRelatedField(
        queryset=Building.objects.all(), required=False, allow_null=True
    )
    unit = serializers.PrimaryKeyRelatedField(
        queryset=Unit.objects.all(), required=False, allow_null=True
    )
    photo = serializers.FileField()

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self.limit_to_organisation("building", "unit")

    def validate(self, attrs):
        targets = [attrs.get("building"), attrs.get("unit")]
        if sum(target is not None for target in targets) != 1:
            raise serializers.ValidationError(
                {"building": _("Send either a building or a unit.")}, code="photo_target_required"
            )
        attrs["target"] = attrs.get("unit") or attrs.get("building")
        return attrs
