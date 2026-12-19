from django.urls import reverse

from billing.tests import conftest as billing_fixtures

# The organisation, property, tenancy and billing fixtures, shared with these tests.
make_user = billing_fixtures.make_user
make_organisation = billing_fixtures.make_organisation
add_member = billing_fixtures.add_member
client_for = billing_fixtures.client_for
landlord = billing_fixtures.landlord
staff_client = billing_fixtures.staff_client
make_building = billing_fixtures.make_building
make_unit = billing_fixtures.make_unit
make_floor = billing_fixtures.make_floor
make_tenant = billing_fixtures.make_tenant
make_lease = billing_fixtures.make_lease
billing_day = billing_fixtures.billing_day
money = billing_fixtures.money
rwf = billing_fixtures.rwf
TODAY = billing_fixtures.TODAY

IMPORTS = reverse("import-list")
CHECK = reverse("import-check")


def row(number=1, **fields):
    """One row as the app sends it: a new tenant renting a new flat in Kigali Heights since
    June 2026, RWF 150,000 a month due on the 5th. A field set to None is left out."""
    values = {
        "row": number,
        "building_name": "Kigali Heights",
        "building_address": "KG 7 Ave, Kacyiru",
        "unit_name": f"A{number}",
        "unit_type": "apartment",
        "full_name": f"Tenant {number}",
        "phone": f"07881234{number:02d}",
        "start_date": "2026-06-01",
        "rent": money(150_000),
        "rent_period_months": 1,
        "due_day": 5,
        **fields,
    }
    return {name: value for name, value in values.items() if value is not None}


def check(client, *rows):
    return client.post(CHECK, {"rows": list(rows)}, format="json")


def save(client, *rows, key="import-1"):
    return client.post(IMPORTS, {"rows": list(rows)}, format="json", HTTP_IDEMPOTENCY_KEY=key)


def errors_of(response, index=0):
    """(field, code) of each problem of one row of a check."""
    return [(error["field"], error["code"]) for error in response.json()["rows"][index]["errors"]]
