"""The records of an import row: its building, unit, tenant and lease (its money is in
imports.money). Each record is made by the service that makes it by hand, in its own
savepoint, so every problem of a row is reported (not only the first) and a refused record
leaves nothing behind. Errors carry the row's field names, for the app to point at."""

from collections import Counter
from dataclasses import dataclass, field

from django.core.exceptions import ValidationError as DjangoValidationError
from django.db import IntegrityError, transaction
from django.utils.translation import gettext_lazy as _
from rest_framework.exceptions import ValidationError

from accounts.encryption import contact_fingerprint
from core.api.errors import flatten_errors
from countries.phone import normalize_phone
from properties import services as property_services
from properties.models import Building, Unit
from properties.serializers import BuildingSerializer, UnitSerializer
from tenancies import services as tenancy_services
from tenancies.models import Tenant
from tenancies.serializers import LeaseSerializer, TenantSerializer

NEW, EXISTING, SAME_AS_ROW = "new", "existing", "same_as_row"
LEASE_TERMS = ("start_date", "end_date", "rent", "rent_period_months", "due_day", "notice_days")

# The row's name for the fields of each record it makes.
BUILDING_FIELDS = {"name": "building_name", "address": "building_address"}
UNIT_FIELDS = {"name": "unit_name", "building": "building_name"}
LEASE_FIELDS = {"unit": "unit_name", "tenant": "full_name", "deposit": "deposit_paid"}

SAVE_FAILED = _("This row could not be saved. Check it and try again.")
ALREADY_A_TENANT = _(
    "A tenant with this contact already exists. Link the row to them, or leave it out."
)


@dataclass
class ImportRun:
    request: object
    actor: object
    counts: Counter = field(default_factory=Counter)
    new_buildings: set = field(default_factory=set)
    new_units: set = field(default_factory=set)
    # Tenants made by this import, and the row that made each.
    new_tenants: dict = field(default_factory=dict)

    @property
    def organisation(self):
        return self.actor.organisation

    def context(self):
        return {"request": self.request, "organisation": self.organisation}


class RowProblem(Exception):  # noqa: N818 (a row's errors, not a failure)
    """What is wrong with one record of a row, in the row's field names."""

    def __init__(self, errors, existing_tenant=None):
        super().__init__(errors)
        self.errors = errors
        self.existing_tenant = existing_tenant


def problem(name, message, code, **extra):
    return RowProblem([{"field": name, "code": code, "message": str(message)}], **extra)


def renamed(detail, names, skip=()):
    return [
        {**error, "field": names.get(error["field"], error["field"])}
        for error in flatten_errors(detail)
        if error["field"] not in skip
    ]


def saved(names, make):
    """Runs `make` in a savepoint: a refused record becomes the row's errors."""
    try:
        with transaction.atomic():
            return make()
    except ValidationError as exc:
        raise RowProblem(renamed(exc.detail, names)) from None
    except IntegrityError:
        raise problem(None, SAVE_FAILED, "save_failed") from None


def _text(value):
    return "" if value is None else str(value).strip()


def _present(**values):
    """Values the row gives; a missing one is reported by the record's own checks."""
    return {name: value for name, value in values.items() if value not in (None, "")}


def _create(service, run, serializer):
    serializer.is_valid(raise_exception=True)
    return service.create(run.request, run.actor, serializer)


def building_for(run, row, chosen):
    """The building the landlord chose, the one named (made by this import or not), or a
    new one."""
    if chosen is not None:
        return chosen, EXISTING
    name = _text(row.get("building_name"))
    if not name:
        raise problem("building_name", _("Choose a building or give its name."), "required")
    found = list(
        Building.objects.filter(
            organisation=run.organisation, name__iexact=name, archived_at__isnull=True
        )[:2]
    )
    if len(found) > 1:
        raise problem(
            "building_name",
            _("Several buildings have this name. Choose one."),
            "building_name_ambiguous",
        )
    if found:
        return found[0], NEW if found[0].pk in run.new_buildings else EXISTING
    serializer = BuildingSerializer(
        data={"name": name, "address": _text(row.get("building_address"))},
        context=run.context(),
    )
    building = saved(BUILDING_FIELDS, lambda: _create(property_services, run, serializer))
    run.new_buildings.add(building.pk)
    run.counts["buildings"] += 1
    return building, NEW


def unit_for(run, row, building):
    name = _text(row.get("unit_name"))
    if not name:
        raise problem("unit_name", _("Give the unit's name."), "required")
    unit = Unit.objects.filter(building=building, name__iexact=name).first()
    if unit is not None:
        return unit, NEW if unit.pk in run.new_units else EXISTING
    serializer = UnitSerializer(
        data={
            "building": building.pk,
            "name": name,
            **_present(unit_type=row.get("unit_type"), size_m2=row.get("size_m2")),
        },
        context=run.context(),
    )
    unit = saved(UNIT_FIELDS, lambda: _create(property_services, run, serializer))
    run.new_units.add(unit.pk)
    run.counts["units"] += 1
    return unit, NEW


def _phone(run, raw):
    try:
        return normalize_phone(raw, run.organisation.country) if raw else None
    except DjangoValidationError:
        return None  # Reported by the tenant's own checks.


def _same_contact(run, row):
    """A tenant with the row's phone or email, and which of the two they share."""
    contacts = (
        ("phone", _phone(run, _text(row.get("phone")))),
        ("email", _text(row.get("email")).lower()),
    )
    for name, value in contacts:
        if not value:
            continue
        tenant = Tenant.objects.filter(
            organisation=run.organisation,
            **{f"{name}_fingerprint": contact_fingerprint(name, value)},
        ).first()
        if tenant is not None:
            return tenant, name
    return None, None


def tenant_for(run, row, chosen):
    """(tenant, how it was found, the row that made it). The same person on several rows
    (several units) is made once; a contact already used by a tenant from before is linked
    only when the landlord chose to."""
    if chosen is not None:
        return chosen, EXISTING, None
    full_name = _text(row.get("full_name"))
    match, contact = _same_contact(run, row)
    if match is not None:
        made_by = run.new_tenants.get(match.pk)
        if made_by is None:
            raise problem(contact, ALREADY_A_TENANT, "tenant_exists", existing_tenant=str(match.pk))
        if match.full_name.casefold() != full_name.casefold():
            raise problem(
                contact,
                _("Row %(row)s has this contact for another name.") % {"row": made_by},
                "duplicate_in_import",
            )
        return match, SAME_AS_ROW, made_by
    serializer = TenantSerializer(
        data=_present(
            full_name=full_name,
            phone=row.get("phone"),
            email=row.get("email"),
            notes=row.get("notes"),
        ),
        context=run.context(),
    )
    tenant = saved({}, lambda: _create(tenancy_services, run, serializer))
    run.new_tenants[tenant.pk] = row.get("row")
    run.counts["tenants"] += 1
    return tenant, NEW, None


def _lease_terms(row):
    terms = {name: row[name] for name in LEASE_TERMS if row.get(name) not in (None, "")}
    if row.get("deposit_paid") is not None:
        terms["deposit"] = row["deposit_paid"]
    return terms


def lease_for(run, row, unit, tenant):
    """The lease, or None when its unit or tenant is not valid: its terms are still
    checked, so the landlord sees every problem of the row at once."""
    terms = _lease_terms(row)
    if unit is None or tenant is None:
        serializer = LeaseSerializer(data=terms, context=run.context())
        if not serializer.is_valid():
            errors = renamed(serializer.errors, LEASE_FIELDS, skip=("unit", "tenant"))
            if errors:
                raise RowProblem(errors)
        return None
    serializer = LeaseSerializer(
        data={**terms, "unit": unit.pk, "tenant": tenant.pk}, context=run.context()
    )
    lease = saved(LEASE_FIELDS, lambda: _create(tenancy_services, run, serializer))
    run.counts["leases"] += 1
    return lease
