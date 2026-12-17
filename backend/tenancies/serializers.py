from decimal import Decimal

from django.core.exceptions import ValidationError as DjangoValidationError
from django.utils.translation import gettext_lazy as _
from rest_framework import serializers

from accounts.encryption import contact_fingerprint
from core.fields import MoneyField
from countries.phone import normalize_phone
from properties.serializers import ArchivableSerializer, OrganisationRecordsMixin
from tenancies.late_fee_terms import LateFeeKind
from tenancies.models import LAST_DUE_DAY, RENT_PERIOD_MONTHS, Lease, Tenant
from tenancies.rules import has_active_lease

# Longest wait before a late fee: a year.
MAX_GRACE_DAYS = 365

TAKEN = {
    "phone": _("Another tenant already has this phone number."),
    "email": _("Another tenant already has this email address."),
}


class MoneyAttributesMixin:
    """Amounts live in two columns behind a MoneyAttribute, which the model constructor does
    not accept: they are set after the record is built (updates set attributes already)."""

    money_fields = ()

    def create(self, validated_data):
        amounts = {
            name: validated_data.pop(name) for name in self.money_fields if name in validated_data
        }
        instance = self.Meta.model(**validated_data)
        for name, value in amounts.items():
            setattr(instance, name, value)
        instance.save()
        return instance


def current_unit_of(tenant):
    """The unit of the tenant's active lease: annotated by lists, looked up otherwise."""
    if hasattr(tenant, "current_unit_id"):
        return tenant.current_unit_id
    lease = tenant.leases.filter(ended_on__isnull=True).only("unit_id").first()
    return None if lease is None else lease.unit_id


class TenantSerializer(ArchivableSerializer):
    organisation = serializers.PrimaryKeyRelatedField(read_only=True)
    phone = serializers.CharField(required=False, allow_null=True, allow_blank=True)
    email = serializers.EmailField(required=False, allow_null=True, allow_blank=True)
    linked = serializers.SerializerMethodField()
    current_unit = serializers.SerializerMethodField()

    class Meta:
        model = Tenant
        fields = (
            "id",
            "organisation",
            "full_name",
            "phone",
            "email",
            "notes",
            "linked",
            "current_unit",
            "archived",
            "created_at",
            "updated_at",
        )
        validators = ()

    def get_linked(self, tenant):
        return tenant.user_id is not None

    def validate_archived(self, archived):
        if archived and self.instance is not None and has_active_lease(self.instance):
            raise serializers.ValidationError(
                _("This tenant has an active lease. End it first."), code="has_active_lease"
            )
        return archived

    def get_current_unit(self, tenant):
        unit = current_unit_of(tenant)
        return None if unit is None else str(unit)

    def validate_phone(self, phone):
        if not phone:
            return None
        try:
            phone = normalize_phone(phone, self.context["organisation"].country)
        except DjangoValidationError as error:
            raise serializers.ValidationError(error.messages, code="invalid_phone") from None
        return self._unused("phone", phone)

    def validate_email(self, email):
        email = (email or "").strip().lower() or None
        return email and self._unused("email", email)

    def _unused(self, field, value):
        taken = Tenant.objects.filter(
            organisation=self.context["organisation"],
            **{f"{field}_fingerprint": contact_fingerprint(field, value)},
        )
        if self.instance is not None:
            taken = taken.exclude(pk=self.instance.pk)
        if taken.exists():
            raise serializers.ValidationError(TAKEN[field], code=f"tenant_{field}_taken")
        return value


class StaffTenantSerializer(TenantSerializer):
    """What staff see: enough to reach a tenant and find their unit, nothing more."""

    class Meta(TenantSerializer.Meta):
        fields = ("id", "organisation", "full_name", "phone", "current_unit", "archived")
        read_only_fields = fields


class LeaseSerializer(MoneyAttributesMixin, OrganisationRecordsMixin, serializers.ModelSerializer):
    money_fields = ("rent", "deposit", "late_fee_amount")
    organisation = serializers.PrimaryKeyRelatedField(read_only=True)
    rent = MoneyField()
    deposit = MoneyField(required=False, allow_null=True)
    rent_period_months = serializers.ChoiceField(choices=RENT_PERIOD_MONTHS)
    due_day = serializers.IntegerField(min_value=1, max_value=LAST_DUE_DAY)
    notice_days = serializers.IntegerField(min_value=0, required=False, allow_null=True)
    late_fee_kind = serializers.ChoiceField(
        choices=LateFeeKind.choices, allow_blank=True, required=False
    )
    late_fee_amount = MoneyField(required=False, allow_null=True)
    late_fee_percent = serializers.DecimalField(
        max_digits=5,
        decimal_places=2,
        min_value=Decimal("0.01"),
        max_value=Decimal(100),
        required=False,
        allow_null=True,
    )
    late_fee_grace_days = serializers.IntegerField(
        min_value=0, max_value=MAX_GRACE_DAYS, required=False, allow_null=True
    )
    acknowledged = serializers.SerializerMethodField()

    class Meta:
        model = Lease
        fields = (
            "id",
            "organisation",
            "unit",
            "tenant",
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
            "billing_starts_on",
            "ended_on",
            "acknowledged",
            "acknowledged_at",
            "created_at",
            "updated_at",
        )
        read_only_fields = ("acknowledged_at", "billing_starts_on")
        validators = ()

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self.limit_to_organisation("unit", "tenant")
        organisation = self.context.get("organisation")
        if organisation is not None:
            # Amounts are in the organisation's currency.
            currency = organisation.country.currency
            self.fields["rent"].expected_currency = currency
            self.fields["deposit"].expected_currency = currency
            self.fields["late_fee_amount"].expected_currency = currency
        if self.instance is not None:
            self.fields["unit"].read_only = True
            self.fields["tenant"].read_only = True

    def get_acknowledged(self, lease):
        return lease.acknowledged_at is not None

    def validate(self, attrs):
        def current(name):
            return attrs.get(name, getattr(self.instance, name, None))

        unit, tenant, start = current("unit"), current("tenant"), current("start_date")
        if self.instance is None and (unit.archived_at or tenant.archived_at):
            raise serializers.ValidationError(
                {"unit": _("Restore the unit and the tenant before adding a lease.")},
                code="archived",
            )
        for name in ("end_date", "ended_on"):
            if current(name) is not None and current(name) < start:
                raise serializers.ValidationError(
                    {name: _("This date is before the lease starts.")}, code="before_start"
                )
        if current("ended_on") is None:
            others = Lease.objects.filter(unit=unit, ended_on__isnull=True)
            if self.instance is not None:
                others = others.exclude(pk=self.instance.pk)
            if others.exists():
                raise serializers.ValidationError(
                    {"unit": _("This unit already has an active lease. End it first.")},
                    code="unit_has_lease",
                )
        return self._late_fee(attrs, current)

    @staticmethod
    def _late_fee(attrs, current):
        """No late fee, or a complete one: the values of the other kind are cleared."""
        kind = current("late_fee_kind") or ""
        attrs["late_fee_kind"] = kind
        if kind == "":
            for name in ("late_fee_amount", "late_fee_percent", "late_fee_grace_days"):
                attrs[name] = None
            return attrs
        needed, cleared = (
            ("late_fee_amount", "late_fee_percent")
            if kind == LateFeeKind.FIXED
            else ("late_fee_percent", "late_fee_amount")
        )
        attrs[cleared] = None
        for name in (needed, "late_fee_grace_days"):
            if current(name) is None:
                raise serializers.ValidationError(
                    {name: _("Complete the late fee, or remove it.")}, code="late_fee_incomplete"
                )
        amount = current("late_fee_amount")
        if amount is not None and amount.hundredths <= 0:
            raise serializers.ValidationError(
                {"late_fee_amount": _("Enter an amount above zero.")}, code="amount_not_positive"
            )
        return attrs
