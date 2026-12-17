"""Billing records for the API and sync. Phones and people create payments, one-off charges
(invoices of the kinds in MANUAL_KINDS) and reversals; everything else is read only."""

from django.utils.translation import gettext_lazy as _
from rest_framework import serializers

from billing import dates
from billing.models import Invoice, Payment, Receipt, Reversal
from core.fields import MoneyField
from properties.serializers import OrganisationRecordsMixin
from tenancies.deposits import made_ms
from tenancies.serializers import MoneyAttributesMixin

# Charges added by hand. Rent, late fees and credits are made by the server.
MANUAL_KINDS = (
    Invoice.Kind.SERVICE_CHARGE,
    Invoice.Kind.UTILITIES,
    Invoice.Kind.OTHER,
    Invoice.Kind.OPENING_BALANCE,
)


def _invalid(field, message, code):
    return serializers.ValidationError({field: message}, code=code)


class BillingRecordSerializer(
    MoneyAttributesMixin, OrganisationRecordsMixin, serializers.ModelSerializer
):
    """Amounts in the organisation's currency, links within the organisation, and when the
    record was made (ms), so phones offer a reversal only while the server accepts one."""

    money_fields = ("amount",)
    organisation = serializers.PrimaryKeyRelatedField(read_only=True)
    made_at = serializers.SerializerMethodField()
    links = ("lease",)

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self.limit_to_organisation(*self.links)
        organisation = self.context.get("organisation")
        if organisation is not None and "amount" in self.fields:
            self.fields["amount"].expected_currency = organisation.country.currency

    def get_made_at(self, record):
        return made_ms(record)

    @staticmethod
    def check_amount(amount):
        if amount.hundredths <= 0:
            raise _invalid("amount", _("Enter an amount above zero."), "amount_not_positive")


class InvoiceSerializer(BillingRecordSerializer):
    amount = MoneyField()
    kind = serializers.ChoiceField(choices=Invoice.Kind.choices)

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
            "recorded_by",
            "created_at",
            "made_at",
        )
        read_only_fields = (
            "number",
            "issue_date",
            "period_start",
            "period_end",
            "credits",
            "late_fee_for",
            "recorded_by",
        )

    def validate(self, attrs):
        if attrs["kind"] not in MANUAL_KINDS:
            raise _invalid("kind", _("This kind of charge is added automatically."), "invalid")
        self.check_amount(attrs["amount"])
        attrs["note"] = attrs.get("note", "").strip()
        if attrs["kind"] == Invoice.Kind.OTHER and not attrs["note"]:
            raise _invalid("note", _("Say what this charge is for."), "note_required")
        return attrs


class PaymentSerializer(BillingRecordSerializer):
    amount = MoneyField()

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
            "note",
            "channel",
            "recorded_by",
            "created_at",
            "made_at",
        )
        read_only_fields = ("channel", "recorded_by")

    def validate(self, attrs):
        self.check_amount(attrs["amount"])
        if attrs["paid_on"] > dates.made_day():
            raise _invalid("paid_on", _("This date has not come yet."), "date_in_future")
        attrs["reference"] = attrs.get("reference", "").strip()
        attrs["note"] = attrs.get("note", "").strip()
        return attrs


class ReceiptSerializer(serializers.ModelSerializer):
    organisation = serializers.PrimaryKeyRelatedField(read_only=True)
    lease = serializers.SerializerMethodField()
    balance_after = MoneyField()

    class Meta:
        model = Receipt
        fields = (
            "id",
            "organisation",
            "payment",
            "lease",
            "number",
            "balance_after",
            "issued_on",
            "created_at",
        )
        read_only_fields = fields

    def get_lease(self, receipt):
        return str(receipt.payment.lease_id)


class ReversalSerializer(BillingRecordSerializer):
    links = ("invoice", "payment")
    # Declared, so "already reversed" is answered by billing.reversals with its own
    # message rather than by a generic uniqueness check.
    invoice = serializers.PrimaryKeyRelatedField(
        queryset=Invoice.objects.all(), required=False, allow_null=True
    )
    payment = serializers.PrimaryKeyRelatedField(
        queryset=Payment.objects.all(), required=False, allow_null=True
    )

    class Meta:
        model = Reversal
        fields = (
            "id",
            "organisation",
            "invoice",
            "payment",
            "reason",
            "reversed_on",
            "recorded_by",
            "created_at",
            "made_at",
        )
        read_only_fields = ("reversed_on", "recorded_by")

    def validate(self, attrs):
        if (attrs.get("invoice") is None) == (attrs.get("payment") is None):
            raise _invalid(
                "invoice", _("Choose one invoice or one payment to reverse."), "required"
            )
        attrs["reason"] = attrs.get("reason", "").strip()
        if not attrs["reason"]:
            raise _invalid("reason", _("Say why this is reversed."), "reason_required")
        return attrs
