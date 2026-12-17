"""Lease documents and invitations as landlords see them, and a lease as its tenant sees
it."""

from rest_framework import serializers

from core.fields import MoneyField
from core.money import Money
from properties.serializers import OrganisationRecordsMixin
from tenancies import deposits
from tenancies.models import DepositEntry, Lease, LeaseDocument, Tenant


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


class _DepositEntry(serializers.ModelSerializer):
    """A deposit movement as the tenant sees it. The reason is the landlord's explanation of
    money kept or undone (deductions and reversals); notes on other entries stay theirs."""

    amount = MoneyField()
    reason = serializers.SerializerMethodField()
    reversed = serializers.SerializerMethodField()

    class Meta:
        model = DepositEntry
        fields = ("id", "kind", "amount", "entry_date", "reason", "reverses", "reversed")
        read_only_fields = fields

    def get_reason(self, entry):
        explained = (DepositEntry.Kind.DEDUCTION, DepositEntry.Kind.REVERSAL)
        return entry.reason if entry.kind in explained else ""

    def get_reversed(self, entry):
        return entry.pk in self.context["reversed_entries"]


class TenantLeaseSerializer(serializers.ModelSerializer):
    """What the tenant confirms (the terms, late fee included), the place, the documents
    and the deposit the landlord holds."""

    organisation_name = serializers.CharField(source="organisation.name")
    place = _Place(source="unit")
    rent = MoneyField()
    deposit = MoneyField(allow_null=True)
    late_fee_amount = MoneyField(allow_null=True)
    deposit_held = serializers.SerializerMethodField()
    deposit_entries = serializers.SerializerMethodField()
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
            "late_fee_kind",
            "late_fee_amount",
            "late_fee_percent",
            "late_fee_grace_days",
            "ended_on",
            "acknowledged",
            "acknowledged_at",
            "deposit_held",
            "deposit_entries",
            "documents",
        )
        read_only_fields = fields

    def get_deposit_held(self, lease):
        """From the entries (each posted to the ledger with it), so a list of leases needs
        no query per lease."""
        entries = {entry.pk: entry for entry in lease.deposit_entries.all()}
        held = Money.zero(lease.rent_currency)
        for entry in entries.values():
            held += deposits.effect(entry.kind, entry.amount, entries.get(entry.reverses_id))
        return held.as_api()

    def get_deposit_entries(self, lease):
        entries = lease.deposit_entries.all()
        reversed_entries = {entry.reverses_id for entry in entries if entry.reverses_id}
        return _DepositEntry(
            entries, many=True, context={"reversed_entries": reversed_entries}
        ).data

    def get_documents(self, lease):
        return [
            {"id": str(document.pk), "kind": document.kind, "pages": document.pages}
            for document in lease.documents.all()
        ]

    def get_acknowledged(self, lease):
        return lease.acknowledged_at is not None
