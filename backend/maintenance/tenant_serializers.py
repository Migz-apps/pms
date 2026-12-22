"""What tenants send and see about their repairs. Never the outside worker's phone number,
nor anything about costs."""

from rest_framework import serializers

from maintenance.models import RepairPhoto, RepairRequest, RepairUpdate
from maintenance.serializers import rating_field, validate_action
from notifications.values import repair_place_of
from tenancies.models import Lease
from tenancies.tenant_views import scoped_to_tenant

Kind = RepairUpdate.Kind

TENANT_ACTIONS = (Kind.CONFIRMED, Kind.NOT_FIXED, Kind.CANCELLED, Kind.NOTE)


def assignee_name(record):
    if record.assignee_id is not None:
        return record.assignee.full_name
    return record.worker_name


class TenantUpdateSerializer(serializers.ModelSerializer):
    assignee_name = serializers.SerializerMethodField()
    by_name = serializers.CharField(source="by.full_name", read_only=True)
    mine = serializers.SerializerMethodField()

    class Meta:
        model = RepairUpdate
        fields = (
            "id",
            "kind",
            "note",
            "changes",
            "assignee_name",
            "rating",
            "by_name",
            "mine",
            "created_at",
        )
        read_only_fields = fields

    def get_assignee_name(self, update):
        return assignee_name(update)

    def get_mine(self, record):
        return record.by_id == self.context["request"].user.pk


class TenantPhotoSerializer(serializers.ModelSerializer):
    mine = serializers.SerializerMethodField()

    class Meta:
        model = RepairPhoto
        fields = ("id", "stage", "width", "height", "position", "mine", "created_at")
        read_only_fields = fields

    def get_mine(self, photo):
        return photo.uploaded_by_id == self.context["request"].user.pk


class TenantRepairSerializer(serializers.ModelSerializer):
    place = serializers.SerializerMethodField()
    assignee_name = serializers.SerializerMethodField()
    updates = TenantUpdateSerializer(many=True, read_only=True)
    photos = TenantPhotoSerializer(many=True, read_only=True)

    class Meta:
        model = RepairRequest
        fields = (
            "id",
            "organisation",
            "lease",
            "place",
            "category",
            "urgency",
            "description",
            "may_enter",
            "visit_times",
            "status",
            "assignee_name",
            "rating",
            "rating_comment",
            "updates",
            "photos",
            "created_at",
            "updated_at",
        )
        read_only_fields = fields

    def get_place(self, repair):
        return repair_place_of(repair)

    def get_assignee_name(self, repair):
        return assignee_name(repair)


class TenantRepairCreateSerializer(serializers.ModelSerializer):
    """A problem in the unit of one of the caller's running leases."""

    lease = serializers.PrimaryKeyRelatedField(queryset=Lease.objects.none())

    class Meta:
        model = RepairRequest
        fields = ("lease", "category", "urgency", "description", "may_enter", "visit_times")

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self.fields["lease"].queryset = scoped_to_tenant(
            Lease.objects.filter(ended_on__isnull=True).select_related("unit"),
            self.context["request"].user,
        )

    def to_representation(self, instance):
        return TenantRepairSerializer(instance, context=self.context).data


class TenantActionSerializer(serializers.ModelSerializer):
    """Confirming, saying it is not fixed, cancelling, or adding a note."""

    kind = serializers.ChoiceField(choices=TENANT_ACTIONS)
    rating = rating_field()

    class Meta:
        model = RepairUpdate
        fields = ("repair", "kind", "note", "rating")

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self.fields["repair"].queryset = scoped_to_tenant(
            RepairRequest.objects.all(), self.context["request"].user, "lease__tenant"
        )

    def validate(self, attrs):
        return validate_action(attrs)

    def to_representation(self, instance):
        return TenantRepairSerializer(instance.repair, context=self.context).data


class TenantPhotoUploadSerializer(serializers.Serializer):
    """A photo of the problem, for one of the caller's repairs."""

    repair = serializers.PrimaryKeyRelatedField(queryset=RepairRequest.objects.none())
    photo = serializers.FileField()

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self.fields["repair"].queryset = scoped_to_tenant(
            RepairRequest.objects.all(), self.context["request"].user, "lease__tenant"
        )
