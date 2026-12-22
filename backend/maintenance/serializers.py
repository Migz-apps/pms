from django.contrib.auth import get_user_model
from django.core.exceptions import ValidationError as DjangoValidationError
from django.utils.translation import gettext_lazy as _
from rest_framework import serializers

from countries.phone import normalize_phone
from maintenance.models import MAX_RATING, MIN_RATING, RepairPhoto, RepairRequest, RepairUpdate
from maintenance.workflow import NEEDS_NOTE
from properties.serializers import OrganisationRecordsMixin

Kind = RepairUpdate.Kind

# What people do to a repair; reporting and changing details have their own requests.
ACTIONS = tuple(kind for kind in Kind.values if kind not in (Kind.REPORTED, Kind.CHANGED))


def validate_action(attrs):
    """The fields each action needs, and only those."""
    kind = attrs["kind"]
    attrs["note"] = (attrs.get("note") or "").strip()
    if kind in NEEDS_NOTE and not attrs["note"]:
        raise serializers.ValidationError({"note": _("Say why.")}, code="note_required")
    if kind == Kind.ASSIGNED:
        attrs["worker_name"] = (attrs.get("worker_name") or "").strip()
        if (attrs.get("assignee") is None) == (not attrs["worker_name"]):
            raise serializers.ValidationError(
                {"assignee": _("Choose one person: a member or a worker from outside.")},
                code="one_assignee_required",
            )
        if attrs.get("assignee") is not None:
            attrs["worker_phone"] = None
    else:
        for name in ("assignee", "worker_name", "worker_phone"):
            attrs.pop(name, None)
    if kind != Kind.CONFIRMED:
        attrs.pop("rating", None)
    return attrs


def rating_field():
    return serializers.IntegerField(
        min_value=MIN_RATING, max_value=MAX_RATING, required=False, allow_null=True
    )


def assignee_name(record):
    """A member's name, or the outside worker's."""
    if record.assignee_id is not None:
        return record.assignee.full_name
    return record.worker_name


class RepairRequestSerializer(OrganisationRecordsMixin, serializers.ModelSerializer):
    organisation = serializers.PrimaryKeyRelatedField(read_only=True)
    worker_phone = serializers.CharField(read_only=True)
    # Phones know members' names but not tenants': names come with the repair.
    reported_by_name = serializers.CharField(source="reported_by.full_name", read_only=True)
    assignee_name = serializers.SerializerMethodField()

    class Meta:
        model = RepairRequest
        fields = (
            "id",
            "organisation",
            "building",
            "unit",
            "lease",
            "reported_by",
            "reported_by_name",
            "category",
            "urgency",
            "description",
            "may_enter",
            "visit_times",
            "status",
            "assignee",
            "assignee_name",
            "worker_name",
            "worker_phone",
            "rating",
            "rating_comment",
            "created_at",
            "updated_at",
        )
        read_only_fields = (
            "lease",
            "reported_by",
            "status",
            "assignee",
            "worker_name",
            "rating",
            "rating_comment",
        )

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self.limit_to_organisation("building", "unit")
        if self.instance is not None:
            self.fields["building"].read_only = True
            self.fields["unit"].read_only = True

    def get_assignee_name(self, repair):
        return assignee_name(repair)

    def validate(self, attrs):
        if self.instance is None:
            building, unit = attrs["building"], attrs.get("unit")
            if unit is not None and unit.building_id != building.pk:
                raise serializers.ValidationError(
                    {"unit": _("This unit is in another building.")}, code="unit_not_in_building"
                )
            if building.archived_at is not None or (unit is not None and unit.archived_at):
                raise serializers.ValidationError(
                    {"building": _("This place is archived.")}, code="place_archived"
                )
        return attrs


class RepairUpdateSerializer(OrganisationRecordsMixin, serializers.ModelSerializer):
    """A step of a repair's history; a new one is an action on the repair."""

    organisation = serializers.PrimaryKeyRelatedField(read_only=True)
    kind = serializers.ChoiceField(choices=ACTIONS)
    assignee = serializers.PrimaryKeyRelatedField(
        queryset=get_user_model().objects.none(), required=False, allow_null=True
    )
    worker_phone = serializers.CharField(
        write_only=True, required=False, allow_null=True, allow_blank=True
    )
    rating = rating_field()
    by_name = serializers.CharField(source="by.full_name", read_only=True)
    assignee_name = serializers.SerializerMethodField()

    class Meta:
        model = RepairUpdate
        fields = (
            "id",
            "organisation",
            "repair",
            "kind",
            "note",
            "changes",
            "assignee",
            "assignee_name",
            "worker_name",
            "worker_phone",
            "rating",
            "by",
            "by_name",
            "created_at",
            "updated_at",
        )
        read_only_fields = ("changes", "by")

    def get_assignee_name(self, update):
        return assignee_name(update)

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self.limit_to_organisation("repair")
        # Only members of the organisation are assigned repairs; others are named workers.
        self.fields["assignee"].queryset = get_user_model().objects.filter(
            memberships__organisation=self.context.get("organisation")
        )

    def validate_worker_phone(self, phone):
        if not phone:
            return None
        try:
            return normalize_phone(phone, self.context["organisation"].country)
        except DjangoValidationError as error:
            raise serializers.ValidationError(error.messages, code="invalid_phone") from None

    def validate(self, attrs):
        return validate_action(attrs)


class RepairPhotoSerializer(serializers.ModelSerializer):
    """A photo's details. The image itself is fetched from its own address, for the people
    who see the repair only."""

    class Meta:
        model = RepairPhoto
        fields = (
            "id",
            "organisation",
            "repair",
            "stage",
            "width",
            "height",
            "position",
            "uploaded_by",
            "created_at",
            "updated_at",
        )
        read_only_fields = fields


class RepairPhotoUploadSerializer(OrganisationRecordsMixin, serializers.Serializer):
    repair = serializers.PrimaryKeyRelatedField(queryset=RepairRequest.objects.all())
    stage = serializers.ChoiceField(choices=RepairPhoto.Stage.choices)
    photo = serializers.FileField()

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self.limit_to_organisation("repair")
