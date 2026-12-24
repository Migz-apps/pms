from django.utils.translation import gettext_lazy as _
from rest_framework import serializers

from billing import dates
from billing.serializers import BillingRecordSerializer
from core.fields import MoneyField
from expenses.models import Expense, ExpensePhoto
from maintenance.models import RepairRequest
from properties.models import Building, Unit
from properties.serializers import OrganisationRecordsMixin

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
    """A cost paid out, for a building, a unit or (no building) every building. A repair's
    cost is recorded against the repair's building and unit, in the repairs category."""

    links = ("repair", "building", "unit")
    amount = MoneyField()
    repair = serializers.PrimaryKeyRelatedField(
        queryset=RepairRequest.objects.all(), required=False, allow_null=True
    )
    building = serializers.PrimaryKeyRelatedField(
        queryset=Building.objects.all(), required=False, allow_null=True
    )
    unit = serializers.PrimaryKeyRelatedField(
        queryset=Unit.objects.all(), required=False, allow_null=True
    )
    category = serializers.ChoiceField(
        choices=Expense.Category.choices, default=Expense.Category.REPAIRS
    )

    class Meta:
        model = Expense
        fields = FIELDS
        read_only_fields = ("reverses", "reason", "recorded_by")

    @staticmethod
    def _place(attrs):
        repair = attrs.get("repair")
        if repair is not None:
            attrs.update(
                building=repair.building,
                unit=repair.unit,
                category=Expense.Category.REPAIRS,
            )
            return
        building, unit = attrs.get("building"), attrs.get("unit")
        if unit is not None and (building is None or unit.building_id != building.pk):
            raise serializers.ValidationError(
                {"unit": _("Choose a unit of this building.")}, code="unit_not_in_building"
            )

    def validate(self, attrs):
        self.check_amount(attrs["amount"])
        self._place(attrs)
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


class ExpensePhotoSerializer(serializers.ModelSerializer):
    """A receipt photo's details. The image itself is fetched from its own address, by owners
    and managers only."""

    class Meta:
        model = ExpensePhoto
        fields = (
            "id",
            "organisation",
            "expense",
            "width",
            "height",
            "position",
            "uploaded_by",
            "created_at",
            "updated_at",
        )
        read_only_fields = fields


class ExpensePhotoUploadSerializer(OrganisationRecordsMixin, serializers.Serializer):
    expense = serializers.PrimaryKeyRelatedField(queryset=Expense.objects.all())
    photo = serializers.FileField()

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self.limit_to_organisation("expense")
