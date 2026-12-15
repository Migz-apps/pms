"""Lease documents and invitations as landlords see them, and a lease as its tenant sees
it."""

from rest_framework import serializers

from core.fields import MoneyField
from properties.serializers import OrganisationRecordsMixin
from tenancies.models import Lease, LeaseDocument, Tenant


class LeaseDocumentSerializer(serializers.ModelSerializer):
    """A document's details. The file itself is fetched from its own address, by owners,
    managers and the lease's tenant only."""

    class Meta:
        model = LeaseDocument
        fields = (
            "id",
            "organisation",
            "lease",
            "kind",
            "pages",
            "size_bytes",
            "position",
            "created_at",
            "updated_at",
        )
        read_only_fields = fields


class DocumentUploadSerializer(OrganisationRecordsMixin, serializers.Serializer):
    lease = serializers.PrimaryKeyRelatedField(queryset=Lease.objects.all())
    file = serializers.FileField()

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self.limit_to_organisation("lease")


class InvitationSerializer(OrganisationRecordsMixin, serializers.Serializer):
    """Asks for a new code for a tenant; the code comes back once, never again."""

    tenant = serializers.PrimaryKeyRelatedField(queryset=Tenant.objects.all(), write_only=True)
    id = serializers.UUIDField(read_only=True)
    code = serializers.CharField(read_only=True)
    expires_at = serializers.DateTimeField(read_only=True)

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self.limit_to_organisation("tenant")


class RedeemSerializer(serializers.Serializer):
    code = serializers.CharField(max_length=32)


class AcceptSerializer(serializers.Serializer):
    """Accepting a request to join: the tenant record to link, or none for a new one."""

    tenant = serializers.UUIDField(required=False, allow_null=True)


class _Place(serializers.Serializer):
    unit = serializers.CharField(source="name")
    building = serializers.CharField(source="building.name")
    address = serializers.CharField(source="building.address")
    landmark = serializers.CharField(source="building.landmark")


class TenantLeaseSerializer(serializers.ModelSerializer):
    """What the tenant confirms: the terms, the place and the documents."""

    organisation_name = serializers.CharField(source="organisation.name")
    place = _Place(source="unit")
    rent = MoneyField()
    deposit = MoneyField(allow_null=True)
    documents = serializers.SerializerMethodField()
    acknowledged = serializers.SerializerMethodField()

    class Meta:
        model = Lease
        fields = (
            "id",
            "organisation",
            "organisation_name",
            "place",
            "start_date",
            "end_date",
            "rent",
            "rent_period_months",
            "due_day",
            "deposit",
            "notice_days",
            "ended_on",
            "acknowledged",
            "acknowledged_at",
            "documents",
        )
        read_only_fields = fields

    def get_documents(self, lease):
        return [
            {"id": str(document.pk), "kind": document.kind, "pages": document.pages}
            for document in lease.documents.all()
        ]

    def get_acknowledged(self, lease):
        return lease.acknowledged_at is not None
