from django.utils.translation import gettext_lazy as _
from rest_framework import serializers

from billing import dates
from billing.serializers import BillingRecordSerializer
from core.fields import MoneyField
from expenses.models import Expense
from maintenance.models import RepairRequest

FIELDS = (
    "id",
    "organisation",
    "building",
    "unit",
    "repair",
    "category",
    "amount",
    "paid_on",
    "method",
    "paid_to",
    "note",
    "reverses",
    "reason",
    "recorded_by",
    "created_at",
    "made_at",
)


class ExpenseSerializer(BillingRecordSerializer):
    """A cost paid out. A repair's cost is recorded against the repair's building and
    unit."""

    links = ("repair",)
    amount = MoneyField()
    repair = serializers.PrimaryKeyRelatedField(queryset=RepairRequest.objects.all())
    category = serializers.ChoiceField(
        choices=Expense.Category.choices, default=Expense.Category.REPAIRS
    )

    class Meta:
        model = Expense
        fields = FIELDS
        read_only_fields = ("building", "unit", "reverses", "reason", "recorded_by")

    def validate(self, attrs):
        self.check_amount(attrs["amount"])
        if attrs["paid_on"] > dates.made_day():
            raise serializers.ValidationError(
                {"paid_on": _("This date has not come yet.")}, code="date_in_future"
            )
        attrs["paid_to"] = attrs.get("paid_to", "").strip()
        attrs["note"] = attrs.get("note", "").strip()
        return attrs


class ExpenseReversalSerializer(BillingRecordSerializer):
    """Undoes one expense for its whole amount, with the reason."""

    links = ("reverses",)
    # Declared, so "already reversed" is answered by expenses.services with its own message
    # rather than by a generic uniqueness check.
    reverses = serializers.PrimaryKeyRelatedField(queryset=Expense.objects.all())
    amount = MoneyField(read_only=True)

    class Meta:
        model = Expense
        fields = FIELDS
        read_only_fields = tuple(name for name in FIELDS if name not in ("reverses", "reason"))

    def validate(self, attrs):
        attrs["reason"] = attrs.get("reason", "").strip()
        if not attrs["reason"]:
            raise serializers.ValidationError(
                {"reason": _("Say why this is reversed.")}, code="reason_required"
            )
        return attrs

    def to_representation(self, instance):
        return ExpenseSerializer(instance, context=self.context).data
