from django.utils.translation import gettext_lazy as _
from rest_framework import serializers

from core.fields import MoneyField
from properties.serializers import OrganisationRecordsMixin
from tenancies.deposits import check_held, check_reversible, made_ms
from tenancies.models import DepositEntry
from tenancies.serializers import MoneyAttributesMixin


def _invalid(field, message, code):
    return serializers.ValidationError({field: message}, code=code)


class DepositEntrySerializer(
    MoneyAttributesMixin, OrganisationRecordsMixin, serializers.ModelSerializer
):
    """A deposit movement, or the reversal of one. Who may reverse, and until when, is
    checked when it is recorded (tenancies.deposits)."""

    money_fields = ("amount",)
    organisation = serializers.PrimaryKeyRelatedField(read_only=True)
    amount = MoneyField()
    # Declared, so "already reversed" is answered by tenancies.deposits with its own
    # message rather than by a generic uniqueness check.
    reverses = serializers.PrimaryKeyRelatedField(
        queryset=DepositEntry.objects.all(), required=False, allow_null=True
    )
    # When it was made (ms), so phones offer a reversal only while the server accepts one.
    made_at = serializers.SerializerMethodField()

    class Meta:
        model = DepositEntry
        fields = (
            "id",
            "organisation",
            "lease",
            "kind",
            "amount",
            "entry_date",
            "reason",
            "reverses",
            "recorded_by",
            "created_at",
            "made_at",
        )
        read_only_fields = ("recorded_by",)

    def get_made_at(self, entry):
        return made_ms(entry)

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self.limit_to_organisation("lease", "reverses")

    def validate(self, attrs):
        lease, amount, kind = attrs["lease"], attrs["amount"], attrs["kind"]
        reverses = attrs.get("reverses")
        if amount.currency != lease.rent.currency:
            raise _invalid(
                "amount",
                _("This amount must be in %(currency)s.") % {"currency": lease.rent.currency},
                "wrong_currency",
            )
        if amount.hundredths <= 0:
            raise _invalid("amount", _("Enter an amount above zero."), "amount_not_positive")
        reason = attrs.get("reason", "").strip()
        if kind == DepositEntry.Kind.DEDUCTION and not reason:
            raise _invalid("reason", _("Say why this amount is kept."), "reason_required")
        if kind == DepositEntry.Kind.REVERSAL:
            self._validate_reversal(lease, amount, reason, reverses)
        elif reverses is not None:
            raise _invalid("reverses", _("Only a reversal names another entry."), "invalid")
        check_held(lease, kind, amount, reverses)
        return attrs

    @staticmethod
    def _validate_reversal(lease, amount, reason, reverses):
        if reverses is None:
            raise _invalid("reverses", _("Choose the entry to reverse."), "required")
        if reverses.lease_id != lease.pk:
            raise _invalid("reverses", _("This entry belongs to another lease."), "invalid")
        check_reversible(reverses)
        if amount != reverses.amount:
            raise _invalid(
                "amount", _("A reversal is for the whole amount of the entry."), "reversal_amount"
            )
        if not reason:
            raise _invalid("reason", _("Say why this entry is reversed."), "reason_required")
