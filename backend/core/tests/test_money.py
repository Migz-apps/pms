from decimal import Decimal

import pytest

from core.money import CurrencyMismatchError, Money, MoneyAttribute


def rwf(text):
    return Money.parse(text, "RWF")


@pytest.mark.parametrize(
    ("text", "hundredths"),
    [
        ("15000", 1_500_000),
        ("15000.5", 1_500_050),
        ("15000.50", 1_500_050),
        ("0.01", 1),
        ("-2.30", -230),
    ],
)
def test_parse_reads_amounts_with_up_to_two_decimals(text, hundredths):
    assert rwf(text).hundredths == hundredths


@pytest.mark.parametrize("text", ["15000.505", "1e5", "15,000", "", "abc", " ", "1.", ".5"])
def test_parse_refuses_anything_else(text):
    with pytest.raises(ValueError, match="at most 2 decimals"):
        rwf(text)


def test_parse_refuses_non_text():
    with pytest.raises(ValueError, match="at most 2 decimals"):
        Money.parse(15000.5, "RWF")


@pytest.mark.parametrize("currency", ["rwf", "RW", "RWFX", "", None])
def test_currency_must_be_an_iso_code(currency):
    with pytest.raises(ValueError, match="ISO 4217"):
        Money(100, currency)


@pytest.mark.parametrize("hundredths", [1.5, Decimal("1"), "100", True])
def test_hundredths_must_be_a_whole_number(hundredths):
    with pytest.raises(TypeError):
        Money(hundredths, "RWF")


@pytest.mark.parametrize(
    ("value", "expected"),
    [
        (Decimal("229.995"), "230.00"),  # half up
        (Decimal("229.994"), "229.99"),
        (Decimal("0.005"), "0.01"),
        (Decimal("-0.005"), "-0.01"),  # half away from zero for refunds
        ("10.125", "10.13"),
        (7, "7.00"),
    ],
)
def test_calculated_amounts_round_half_up_at_the_second_decimal(value, expected):
    assert Money.from_decimal(value, "RWF").amount == Decimal(expected)


@pytest.mark.parametrize("value", [0.1, "NaN", "Infinity", "abc", None])
def test_calculated_amounts_must_be_exact_and_finite(value):
    with pytest.raises((TypeError, ValueError)):
        Money.from_decimal(value, "RWF")


def test_fee_share_keeps_fractions_of_a_franc():
    rent = rwf("15333")

    assert rent.percentage("1.5") == rwf("230.00")  # 229.995 rounded half up
    assert rwf("150").percentage("1.5") == rwf("2.25")


def test_floats_are_refused_in_calculations():
    with pytest.raises(TypeError):
        rwf("100").percentage(1.5)
    with pytest.raises(TypeError):
        rwf("100").times(0.5)


def test_addition_and_subtraction_are_exact():
    assert rwf("0.10") + rwf("0.20") == rwf("0.30")
    assert rwf("100") - rwf("0.01") == rwf("99.99")
    assert -rwf("5") == rwf("-5")


def test_different_currencies_never_mix():
    with pytest.raises(CurrencyMismatchError):
        rwf("1") + Money.parse("1", "KES")
    with pytest.raises(CurrencyMismatchError):
        rwf("1") < Money.parse("1", "KES")  # noqa: B015
    assert rwf("1") != Money.parse("1", "KES")


def test_amounts_compare_within_a_currency():
    assert rwf("1") < rwf("2")
    assert rwf("2") >= rwf("2")
    assert max(rwf("5"), rwf("7.50")) == rwf("7.50")


def test_money_cannot_be_combined_with_plain_numbers():
    with pytest.raises(TypeError):
        rwf("1") + 1


@pytest.mark.parametrize(
    ("total", "ratios", "expected"),
    [
        ("100", [1, 1, 1], ["33.34", "33.33", "33.33"]),
        ("0.05", [1, 1], ["0.03", "0.02"]),
        ("100", [70, 30], ["70.00", "30.00"]),
        ("10", [1, 0, 1], ["5.00", "0.00", "5.00"]),
        ("-100", [1, 1, 1], ["-33.34", "-33.33", "-33.33"]),
        ("1", [2, 1], ["0.67", "0.33"]),
    ],
)
def test_allocation_never_loses_a_hundredth(total, ratios, expected):
    parts = rwf(total).allocate(ratios)

    assert parts == [rwf(e) for e in expected]
    assert sum(parts, Money.zero("RWF")) == rwf(total)


@pytest.mark.parametrize("ratios", [[], [0, 0], [1, -1], [0.5, 0.5], [True, 1]])
def test_allocation_needs_valid_ratios(ratios):
    with pytest.raises(ValueError, match=r"[Rr]atio"):
        rwf("100").allocate(ratios)


def test_split_into_equal_parts():
    parts = rwf("1000").split(3)

    assert [str(p.amount) for p in parts] == ["333.34", "333.33", "333.33"]


@pytest.mark.parametrize(
    ("text", "shown"),
    [
        ("15000", "RWF 15,000"),
        ("15000.50", "RWF 15,000.50"),
        ("1234567.05", "RWF 1,234,567.05"),
        ("0", "RWF 0"),
        ("-2500.5", "RWF -2,500.50"),
    ],
)
def test_display_shows_decimals_only_when_needed(text, shown):
    assert str(rwf(text)) == shown


def test_api_form_always_has_two_decimals_as_text():
    assert rwf("15000").as_api() == {"amount": "15000.00", "currency": "RWF"}


class Lease:
    rent = MoneyAttribute()

    def __init__(self):
        self.rent_hundredths = None
        self.rent_currency = None


def test_money_attribute_reads_and_writes_two_columns():
    lease = Lease()

    lease.rent = rwf("150000.50")

    assert (lease.rent_hundredths, lease.rent_currency) == (15_000_050, "RWF")
    assert lease.rent == rwf("150000.50")


def test_money_attribute_can_be_empty():
    lease = Lease()

    assert lease.rent is None
    lease.rent = rwf("1")
    lease.rent = None
    assert (lease.rent_hundredths, lease.rent_currency) == (None, None)


def test_money_attribute_refuses_plain_numbers():
    with pytest.raises(TypeError):
        Lease().rent = 15000
