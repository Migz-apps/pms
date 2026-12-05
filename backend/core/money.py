"""Money: whole hundredths of the currency's main unit, always with its currency.

Every currency keeps exactly 2 decimals, even those that normally have none (RWF): the
platform's share of a payment can be a fraction of a franc. Rounding happens only when an
amount is calculated, half up at the 2nd decimal. Floats are refused everywhere.
"""

import functools
import re
from dataclasses import dataclass
from decimal import ROUND_HALF_UP, Decimal, InvalidOperation

HUNDREDTHS_PER_UNIT = 100
HUNDREDTH = Decimal("0.01")
CURRENCY_CODE = re.compile(r"^[A-Z]{3}$")
# Text amounts accepted from people and other systems: optional minus, at most 2 decimals.
AMOUNT_TEXT = re.compile(r"^-?\d+(\.\d{1,2})?$")


class CurrencyMismatchError(ValueError):
    """Raised when amounts in different currencies are combined or compared."""


def _exact(value):
    """`value` as a finite Decimal. Floats are refused: 0.1 is not exactly 0.1 in binary."""
    if isinstance(value, float):
        raise TypeError("Floats are not exact: use Decimal, int or str.")
    try:
        decimal = Decimal(value)
    except (InvalidOperation, TypeError, ValueError):
        raise ValueError(f"Not a number: {value!r}") from None
    if not decimal.is_finite():
        raise ValueError(f"Not a finite number: {value!r}")
    return decimal


@functools.total_ordering
@dataclass(frozen=True, slots=True)
class Money:
    hundredths: int
    currency: str

    def __post_init__(self):
        if isinstance(self.hundredths, bool) or not isinstance(self.hundredths, int):
            raise TypeError("Money is stored as a whole number of hundredths.")
        if not isinstance(self.currency, str) or not CURRENCY_CODE.match(self.currency):
            raise ValueError(f"Not an ISO 4217 currency code: {self.currency!r}")

    @classmethod
    def zero(cls, currency):
        return cls(0, currency)

    @classmethod
    def parse(cls, text, currency):
        """An amount as sent by people or other systems ("15000.50"). More than 2 decimals is
        refused rather than silently rounded."""
        if not isinstance(text, str) or not AMOUNT_TEXT.match(text.strip()):
            raise ValueError(f"Not an amount with at most 2 decimals: {text!r}")
        return cls(int(Decimal(text.strip()) * HUNDREDTHS_PER_UNIT), currency)

    @classmethod
    def from_decimal(cls, value, currency):
        """A calculated amount, rounded half up at the 2nd decimal."""
        rounded = _exact(value).quantize(HUNDREDTH, rounding=ROUND_HALF_UP)
        return cls(int(rounded * HUNDREDTHS_PER_UNIT), currency)

    @property
    def amount(self):
        """The amount in main units with exactly 2 decimals, e.g. Decimal("15000.50")."""
        return (Decimal(self.hundredths) / HUNDREDTHS_PER_UNIT).quantize(HUNDREDTH)

    def __str__(self):
        """For people: decimals only when they are not zero ("RWF 15,000", "RWF 15,000.50")."""
        units, cents = divmod(abs(self.hundredths), HUNDREDTHS_PER_UNIT)
        sign = "-" if self.hundredths < 0 else ""
        text = f"{sign}{units:,}" + (f".{cents:02d}" if cents else "")
        return f"{self.currency} {text}"

    def as_api(self):
        """For machines: the amount as text with 2 decimals, so nothing turns it into a float."""
        return {"amount": str(self.amount), "currency": self.currency}

    def _same_currency(self, other):
        if not isinstance(other, Money):
            return NotImplemented
        if other.currency != self.currency:
            raise CurrencyMismatchError(f"Cannot combine {self.currency} with {other.currency}.")
        return other

    def __add__(self, other):
        other = self._same_currency(other)
        if other is NotImplemented:
            return other
        return Money(self.hundredths + other.hundredths, self.currency)

    def __sub__(self, other):
        other = self._same_currency(other)
        if other is NotImplemented:
            return other
        return Money(self.hundredths - other.hundredths, self.currency)

    def __neg__(self):
        return Money(-self.hundredths, self.currency)

    def __lt__(self, other):
        other = self._same_currency(other)
        if other is NotImplemented:
            return other
        return self.hundredths < other.hundredths

    def times(self, factor):
        """Multiplied by an exact factor (int, Decimal or str), rounded half up."""
        return Money.from_decimal(self.amount * _exact(factor), self.currency)

    def percentage(self, rate):
        """`rate` percent of this amount, e.g. a 1.5 % fee: amount.percentage("1.5")."""
        return self.times(_exact(rate) / 100)

    def allocate(self, ratios):
        """Split by ratios into parts that always add up exactly to this amount.

        Leftover hundredths go to the parts with the largest remainders (earlier parts first
        on ties), so nobody loses or gains more than one hundredth.
        """
        whole_numbers = all(isinstance(r, int) and not isinstance(r, bool) for r in ratios)
        if not ratios or not whole_numbers or any(r < 0 for r in ratios):
            raise ValueError("Ratios must be a non-empty list of non-negative whole numbers.")
        total_ratio = sum(ratios)
        if total_ratio == 0:
            raise ValueError("At least one ratio must be above zero.")
        sign = -1 if self.hundredths < 0 else 1
        whole = abs(self.hundredths)
        shares = [whole * ratio // total_ratio for ratio in ratios]
        remainders = [whole * ratio % total_ratio for ratio in ratios]
        leftover = whole - sum(shares)
        by_remainder = sorted(range(len(ratios)), key=lambda i: -remainders[i])
        for index in by_remainder[:leftover]:
            shares[index] += 1
        return [Money(sign * share, self.currency) for share in shares]

    def split(self, parts):
        """Equal parts that add up exactly to this amount."""
        return self.allocate([1] * parts)


class MoneyAttribute:
    """Reads and writes one Money stored in two columns: `<name>_hundredths` and `<name>_currency`.

    In a model:
        rent_hundredths = models.BigIntegerField()
        rent_currency = models.CharField(max_length=3)
        rent = MoneyAttribute()
    """

    def __set_name__(self, owner, name):
        self.hundredths_field = f"{name}_hundredths"
        self.currency_field = f"{name}_currency"

    def __get__(self, instance, owner=None):
        if instance is None:
            return self
        hundredths = getattr(instance, self.hundredths_field)
        currency = getattr(instance, self.currency_field)
        if hundredths is None or not currency:
            return None
        return Money(hundredths, currency)

    def __set__(self, instance, value):
        if value is not None and not isinstance(value, Money):
            raise TypeError("Assign a Money value (or None).")
        setattr(instance, self.hundredths_field, None if value is None else value.hundredths)
        setattr(instance, self.currency_field, None if value is None else value.currency)
