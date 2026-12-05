import pytest
from django.core.exceptions import ValidationError
from django.db import IntegrityError, transaction

from countries.models import Country


@pytest.mark.django_db
def test_rwanda_is_configured_by_migration():
    rwanda = Country.objects.get(code="RW")

    assert rwanda.currency == "RWF"
    assert rwanda.calling_code == "250"
    assert rwanda.trunk_prefix == "0"
    assert rwanda.national_number_length == 9
    assert rwanda.mobile_prefixes == ["72", "73", "78", "79"]
    assert rwanda.languages == ["rw", "en", "fr"]
    assert rwanda.default_language == "rw"
    assert rwanda.timezone == "Africa/Kigali"
    assert rwanda.date_format == "DD/MM/YYYY"


@pytest.mark.django_db
def test_rwanda_settings_pass_validation():
    Country.objects.get(code="RW").full_clean()


@pytest.mark.django_db
def test_default_language_must_be_offered():
    rwanda = Country.objects.get(code="RW")
    rwanda.languages = ["en"]

    with pytest.raises(ValidationError) as error:
        rwanda.full_clean()

    assert "default_language" in error.value.message_dict


@pytest.mark.django_db
def test_time_zone_must_exist():
    rwanda = Country.objects.get(code="RW")
    rwanda.timezone = "Africa/Kigal"

    with pytest.raises(ValidationError) as error:
        rwanda.full_clean()

    assert "timezone" in error.value.message_dict


@pytest.mark.django_db
def test_database_refuses_a_non_iso_country_code():
    country = Country.objects.get(code="RW")
    country.code = "rw"

    with pytest.raises(IntegrityError), transaction.atomic():
        country.save(force_insert=True)


@pytest.mark.django_db
def test_database_refuses_a_non_iso_currency_code():
    country = Country.objects.get(code="RW")
    country.currency = "Rwf"

    with pytest.raises(IntegrityError), transaction.atomic():
        country.save()
