from typing import ClassVar

from django.utils.translation import gettext_lazy as _
from rest_framework import serializers

from core.money import Money


class MoneyField(serializers.Field):
    """API representation of Money: {"amount": "15000.50", "currency": "RWF"}.

    The amount is text in both directions: JSON numbers would be read as floats.
    """

    # Messages go through str.format, so literal braces are doubled.
    default_error_messages: ClassVar[dict[str, str]] = {
        "invalid": _('Send {{"amount": "<text>", "currency": "<ISO code>"}}.'),
        "invalid_amount": _('Send the amount as text with at most 2 decimals, e.g. "15000.50".'),
        "invalid_currency": _("Use a three-letter ISO currency code, e.g. RWF."),
        "wrong_currency": _("This amount must be in {expected}."),
    }

    def __init__(self, *, currency=None, **kwargs):
        """`currency`, when given, is the only currency accepted for this field."""
        self.expected_currency = currency
        super().__init__(**kwargs)

    def to_representation(self, value):
        return value.as_api()

    def to_internal_value(self, data):
        if not isinstance(data, dict) or set(data) != {"amount", "currency"}:
            self.fail("invalid")
        currency = data["currency"]
        try:
            Money.zero(currency)
        except ValueError:
            self.fail("invalid_currency")
        if self.expected_currency and currency != self.expected_currency:
            self.fail("wrong_currency", expected=self.expected_currency)
        try:
            return Money.parse(data["amount"], currency)
        except ValueError:
            self.fail("invalid_amount")
