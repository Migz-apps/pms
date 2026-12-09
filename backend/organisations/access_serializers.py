"""Landlord requests, tenant requests and the caller's roles."""

from rest_framework import serializers

from organisations.models import LandlordApplication, Organisation, TenantRequest

MIN_UNITS = 1


class OrganisationSummarySerializer(serializers.ModelSerializer):
    class Meta:
        model = Organisation
        fields = ("id", "name")


class LandlordApplicationSerializer(serializers.ModelSerializer):
    unit_count = serializers.IntegerField(min_value=MIN_UNITS)
    organisation = OrganisationSummarySerializer(read_only=True)

    class Meta:
        model = LandlordApplication
        fields = (
            "id",
            "organisation_name",
            "unit_count",
            "area",
            "status",
            "rejection_reason",
            "organisation",
            "created_at",
            "reviewed_at",
        )
        read_only_fields = ("status", "rejection_reason", "reviewed_at")


class FindLandlordSerializer(serializers.Serializer):
    identifier = serializers.CharField(max_length=254, help_text="The landlord's phone or email.")


class TenantRequestSerializer(serializers.ModelSerializer):
    """A request as its sender sees it."""

    organisation = serializers.PrimaryKeyRelatedField(
        queryset=Organisation.objects.filter(closed_at__isnull=True)
    )
    organisation_name = serializers.CharField(source="organisation.name", read_only=True)

    class Meta:
        model = TenantRequest
        fields = (
            "id",
            "organisation",
            "organisation_name",
            "message",
            "status",
            "created_at",
            "decided_at",
        )
        read_only_fields = ("status", "decided_at")


class IncomingTenantRequestSerializer(serializers.ModelSerializer):
    """A request as the landlord sees it: who is asking, and how to reach them."""

    full_name = serializers.CharField(source="user.full_name", read_only=True)
    phone = serializers.CharField(source="user.phone", read_only=True)
    email = serializers.CharField(source="user.email", read_only=True)

    class Meta:
        model = TenantRequest
        fields = (
            "id",
            "full_name",
            "phone",
            "email",
            "message",
            "status",
            "created_at",
            "decided_at",
        )
        read_only_fields = fields
