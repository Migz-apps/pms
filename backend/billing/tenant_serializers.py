"""Billing records as the lease's tenant sees them. Only what concerns their money: never
the landlord's notes on payments, who recorded a record or the phone's IDs."""

from rest_framework import serializers

from billing.models import Invoice, Payment, Receipt, Reversal
from core.fields import MoneyField


class _Reversal(serializers.ModelSerializer):
    class Meta:
        model = Reversal
        fields = ("id", "reason", "reversed_on")
        read_only_fields = fields


class _Receipt(serializers.ModelSerializer):
    balance_after = MoneyField()

    class Meta:
        model = Receipt
        fields = ("id", "number", "balance_after", "issued_on")
        read_only_fields = fields


class _Reversible(serializers.ModelSerializer):
    reversal = serializers.SerializerMethodField()

    def get_reversal(self, record):
        reversal = getattr(record, "reversal", None)
        return None if reversal is None else _Reversal(reversal).data


class TenantInvoiceSerializer(_Reversible):
    """A charge; its note says what it is for (for example "water pump repair")."""

    amount = MoneyField()

    class Meta:
        model = Invoice
        fields = (
            "id",
            "organisation",
            "lease",
            "kind",
            "number",
            "amount",
            "issue_date",
            "due_date",
            "period_start",
            "period_end",
            "note",
            "credits",
            "late_fee_for",
            "created_at",
            "reversal",
        )
        read_only_fields = fields


class TenantPaymentSerializer(_Reversible):
    amount = MoneyField()
    receipt = serializers.SerializerMethodField()

    class Meta:
        model = Payment
        fields = (
            "id",
            "organisation",
            "lease",
            "amount",
            "paid_on",
            "method",
            "reference",
            "channel",
            "created_at",
            "receipt",
            "reversal",
        )
        read_only_fields = fields

    def get_receipt(self, payment):
        receipt = getattr(payment, "receipt", None)
        return None if receipt is None else _Receipt(receipt).data


class OrganisationQuerySerializer(serializers.Serializer):
    organisation = serializers.UUIDField()
