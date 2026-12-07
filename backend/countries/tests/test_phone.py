import pytest
from django.core.exceptions import ValidationError

from countries.models import Country
from countries.phone import normalize_phone

RWANDA_MOBILE = "+250788123456"


@pytest.mark.django_db
@pytest.mark.parametrize(
    "typed",
    [
        "0788123456",
        "0788 123 456",
        "0788-123-456",
        "(0788) 123.456",
        "788123456",
        "250788123456",
        "+250788123456",
        "+250 788 123 456",
        "00250788123456",
    ],
)
def test_rwanda_numbers_are_stored_in_international_format(typed):
    assert normalize_phone(typed) == RWANDA_MOBILE


@pytest.mark.django_db
@pytest.mark.parametrize("prefix", ["72", "73", "78", "79"])
def test_every_rwanda_mobile_prefix_is_accepted(prefix):
    assert normalize_phone(f"0{prefix}1234567") == f"+250{prefix}1234567"


@pytest.mark.django_db
@pytest.mark.parametrize(
    "typed",
    [
        "",
        "0788 123 45",  # too short
        "0788 123 4567",  # too long
        "0758 123 456",  # not a mobile prefix
        "0252 123 456",  # landline
        "+25078812345",  # Rwanda code, wrong length
        "0788 12A 456",  # letters
        "+0788123456",  # international numbers never start with 0
        "+1234567",  # too short for any country
        "+1234567890123456",  # too long for any country
    ],
)
def test_invalid_numbers_are_refused(typed):
    with pytest.raises(ValidationError) as error:
        normalize_phone(typed)

    assert error.value.code == "invalid_phone"


@pytest.mark.django_db
def test_numbers_from_countries_without_rules_get_a_basic_check():
    assert normalize_phone("+44 7911 123456") == "+447911123456"


@pytest.mark.django_db
def test_national_numbers_follow_the_given_country():
    kenya = Country.objects.create(
        code="KE",
        name="Kenya",
        currency="KES",
        calling_code="254",
        trunk_prefix="0",
        national_number_length=9,
        mobile_prefixes=["7", "1"],
        languages=["en"],
        default_language="en",
        timezone="Africa/Nairobi",
    )

    assert normalize_phone("0712 345 678", country=kenya) == "+254712345678"
    assert normalize_phone("+254712345678") == "+254712345678"
