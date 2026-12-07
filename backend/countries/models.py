import zoneinfo

from django.conf import settings
from django.contrib.postgres.fields import ArrayField
from django.core.exceptions import ValidationError
from django.core.validators import MaxValueValidator, MinValueValidator, RegexValidator
from django.db import models
from django.utils.translation import gettext_lazy as _

from sync.models import SyncTrackedModel

DIGITS = RegexValidator(r"^\d+$", _("Use digits only."))
ISO_COUNTRY_CODE = r"^[A-Z]{2}$"
ISO_CURRENCY_CODE = r"^[A-Z]{3}$"
MIN_NATIONAL_NUMBER_LENGTH = 4
MAX_NATIONAL_NUMBER_LENGTH = 14


class DateFormat(models.TextChoices):
    DAY_MONTH_YEAR = "DD/MM/YYYY", "DD/MM/YYYY"
    MONTH_DAY_YEAR = "MM/DD/YYYY", "MM/DD/YYYY"
    YEAR_MONTH_DAY = "YYYY-MM-DD", "YYYY-MM-DD"


class Country(SyncTrackedModel):
    """Settings that differ per country. Reference data keyed by the ISO 3166-1 code."""

    code = models.CharField(
        max_length=2,
        primary_key=True,
        validators=[RegexValidator(ISO_COUNTRY_CODE, _("Use the two-letter ISO code, e.g. RW."))],
    )
    name = models.CharField(max_length=100)
    currency = models.CharField(
        max_length=3,
        validators=[
            RegexValidator(ISO_CURRENCY_CODE, _("Use the three-letter ISO code, e.g. RWF."))
        ],
    )
    calling_code = models.CharField(max_length=3, validators=[DIGITS])
    # Digit dialled before national numbers inside the country, e.g. 0788… in Rwanda.
    trunk_prefix = models.CharField(max_length=2, blank=True, validators=[DIGITS])
    national_number_length = models.PositiveSmallIntegerField(
        validators=[
            MinValueValidator(MIN_NATIONAL_NUMBER_LENGTH),
            MaxValueValidator(MAX_NATIONAL_NUMBER_LENGTH),
        ]
    )
    mobile_prefixes = ArrayField(models.CharField(max_length=4, validators=[DIGITS]))
    languages = ArrayField(models.CharField(max_length=8, choices=settings.LANGUAGES))
    default_language = models.CharField(max_length=8, choices=settings.LANGUAGES)
    timezone = models.CharField(max_length=64)
    date_format = models.CharField(
        max_length=10, choices=DateFormat.choices, default=DateFormat.DAY_MONTH_YEAR
    )

    class Meta:
        verbose_name_plural = "countries"
        ordering = ("name",)
        constraints = (
            models.CheckConstraint(
                condition=models.Q(code__regex=ISO_COUNTRY_CODE), name="country_code_iso"
            ),
            models.CheckConstraint(
                condition=models.Q(currency__regex=ISO_CURRENCY_CODE), name="country_currency_iso"
            ),
        )

    def __str__(self):
        return self.name

    def clean(self):
        super().clean()
        errors = {}
        if self.default_language and self.default_language not in (self.languages or []):
            errors["default_language"] = _("The default language must be one of the languages.")
        if self.timezone not in zoneinfo.available_timezones():
            errors["timezone"] = _("Use an IANA time zone name, e.g. Africa/Kigali.")
        if errors:
            raise ValidationError(errors)
