import pytest
from rest_framework import serializers

from core.fields import MoneyField
from core.money import Money


class PaymentSerializer(serializers.Serializer):
    amount = MoneyField()


class RwandaRentSerializer(serializers.Serializer):
    rent = MoneyField(currency="RWF")


def test_reads_amount_text_and_currency():
    serializer = PaymentSerializer(data={"amount": {"amount": "15000.50", "currency": "RWF"}})

    assert serializer.is_valid(), serializer.errors
    assert serializer.validated_data["amount"] == Money(1_500_050, "RWF")


def test_writes_amount_as_text_with_two_decimals():
    data = PaymentSerializer({"amount": Money(1_500_000, "RWF")}).data

    assert data == {"amount": {"amount": "15000.00", "currency": "RWF"}}


@pytest.mark.parametrize(
    ("value", "code"),
    [
        ({"amount": 15000.5, "currency": "RWF"}, "invalid_amount"),  # JSON number: float
        ({"amount": 15000, "currency": "RWF"}, "invalid_amount"),
        ({"amount": "15000.505", "currency": "RWF"}, "invalid_amount"),
        ({"amount": "15000", "currency": "rwf"}, "invalid_currency"),
        ({"amount": "15000"}, "invalid"),
        ({"amount": "1", "currency": "RWF", "extra": "x"}, "invalid"),
        ("15000 RWF", "invalid"),
    ],
)
def test_refuses_anything_inexact_or_incomplete(value, code):
    serializer = PaymentSerializer(data={"amount": value})

    assert not serializer.is_valid()
    assert serializer.errors["amount"][0].code == code


def test_shape_error_explains_the_expected_format():
    serializer = PaymentSerializer(data={"amount": "15000 RWF"})

    assert not serializer.is_valid()
    assert str(serializer.errors["amount"][0]) == (
        'Send {"amount": "<text>", "currency": "<ISO code>"}.'
    )


def test_can_require_one_currency():
    serializer = RwandaRentSerializer(data={"rent": {"amount": "100", "currency": "KES"}})

    assert not serializer.is_valid()
    assert serializer.errors["rent"][0].code == "wrong_currency"
    assert "RWF" in str(serializer.errors["rent"][0])
