from django.contrib.auth import get_user_model
from django.utils.translation import gettext_lazy as _
from rest_framework import serializers

from properties.serializers import OrganisationRecordsMixin
from tasks.models import Task, TaskPhoto, TaskUpdate
from tasks.workflow import NEEDS_NOTE

Kind = TaskUpdate.Kind

# What people do to a task; giving it and changing its details have their own requests.
ACTIONS = (Kind.DONE, Kind.REOPENED, Kind.CANCELLED)


def members_of(organisation):
    return get_user_model().objects.filter(memberships__organisation=organisation)


class TaskSerializer(OrganisationRecordsMixin, serializers.ModelSerializer):
    organisation = serializers.PrimaryKeyRelatedField(read_only=True)
    assignee = serializers.PrimaryKeyRelatedField(queryset=get_user_model().objects.none())
    # Staff may not have the building on their phone: its name comes with the task.
    building_name = serializers.CharField(source="building.name", read_only=True)
    unit_name = serializers.CharField(source="unit.name", read_only=True, default="")
    assignee_name = serializers.CharField(source="assignee.full_name", read_only=True)
    created_by_name = serializers.CharField(source="created_by.full_name", read_only=True)

    class Meta:
        model = Task
        fields = (
            "id",
            "organisation",
            "building",
            "building_name",
            "unit",
            "unit_name",
            "title",
            "details",
            "assignee",
            "assignee_name",
            "due_on",
            "photo_needed",
            "status",
            "created_by",
            "created_by_name",
            "created_at",
            "updated_at",
        )
        read_only_fields = ("status", "created_by")

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self.limit_to_organisation("building", "unit")
        self.fields["assignee"].queryset = members_of(self.context.get("organisation"))
        if self.instance is not None:
            self.fields["building"].read_only = True
            self.fields["unit"].read_only = True

    def validate_title(self, title):
        title = title.strip()
        if not title:
            raise serializers.ValidationError(_("Say what is to be done."), code="blank")
        return title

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
        if "details" in attrs:
            attrs["details"] = attrs["details"].strip()
        return attrs


class TaskUpdateSerializer(OrganisationRecordsMixin, serializers.ModelSerializer):
    """A step of a task's history; a new one is an action on the task."""

    organisation = serializers.PrimaryKeyRelatedField(read_only=True)
    kind = serializers.ChoiceField(choices=ACTIONS)
    by_name = serializers.CharField(source="by.full_name", read_only=True)
    assignee_name = serializers.CharField(source="assignee.full_name", read_only=True, default="")

    class Meta:
        model = TaskUpdate
        fields = (
            "id",
            "organisation",
            "task",
            "kind",
            "note",
            "changes",
            "assignee",
            "assignee_name",
            "by",
            "by_name",
            "created_at",
            "updated_at",
        )
        read_only_fields = ("changes", "assignee", "by")

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self.limit_to_organisation("task")

    def validate(self, attrs):
        attrs["note"] = (attrs.get("note") or "").strip()
        if attrs["kind"] in NEEDS_NOTE and not attrs["note"]:
            raise serializers.ValidationError({"note": _("Say why.")}, code="note_required")
        return attrs


class TaskPhotoSerializer(serializers.ModelSerializer):
    """A photo's details. The image itself is fetched from its own address, for the people
    who see the task only."""

    class Meta:
        model = TaskPhoto
        fields = (
            "id",
            "organisation",
            "task",
            "width",
            "height",
            "position",
            "uploaded_by",
            "created_at",
            "updated_at",
        )
        read_only_fields = fields


class TaskPhotoUploadSerializer(OrganisationRecordsMixin, serializers.Serializer):
    task = serializers.PrimaryKeyRelatedField(queryset=Task.objects.all())
    photo = serializers.FileField()

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self.limit_to_organisation("task")
