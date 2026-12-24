"""The period and place a report or statement covers, from the query string: `from` and `to`
(both days included) and an optional `building`."""

from dataclasses import dataclass
from datetime import date, timedelta

from django.core.exceptions import ValidationError as DjangoValidationError
from django.utils.dateparse import parse_date
from django.utils.translation import gettext_lazy as _
from rest_framework.exceptions import ValidationError

from properties.models import Building

# A year, leap years included; longer summaries are the tax reports' (roadmap step 20).
LONGEST = timedelta(days=366)


@dataclass(frozen=True)
class Period:
    start: date
    end: date
    # None: every building, and the costs of every building.
    building: Building | None = None


def _day(params, name):
    value = params.get(name)
    day = parse_date(value) if value else None
    if day is None:
        raise ValidationError({name: _("Enter a date as YYYY-MM-DD.")}, code="invalid")
    return day


def _building(params, organisation):
    value = params.get("building")
    if not value:
        return None
    try:
        return Building.objects.get(organisation=organisation, pk=value)
    except (Building.DoesNotExist, DjangoValidationError, ValueError):
        # Unknown, malformed or someone else's: the same answer, revealing nothing.
        raise ValidationError(
            {"building": _("Choose one of your buildings.")}, code="does_not_exist"
        ) from None


def period_from(params, organisation):
    start, end = _day(params, "from"), _day(params, "to")
    if end < start:
        raise ValidationError({"to": _("The end comes before the start.")}, code="period_reversed")
    if end - start >= LONGEST:
        raise ValidationError(
            {"to": _("Choose a period of one year at most.")}, code="period_too_long"
        )
    return Period(start, end, _building(params, organisation))
