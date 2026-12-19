"""Checking and saving an import through the API: a check saves nothing, saving is all or
nothing, retries save once, and only owners and managers import."""

import datetime

import pytest

from audit.models import AuditEvent
from billing.models import Invoice
from imports.serializers import MAX_IMPORT_ROWS
from imports.tests.conftest import CHECK, check, money, row, rwf, save
from ledger.models import LedgerLine
from organisations.models import Role
from properties.models import Building, Unit
from tenancies.models import DepositEntry, Lease, Tenant

ALL_COUNTS = {
    "buildings": 1,
    "units": 2,
    "tenants": 2,
    "leases": 2,
    "deposits": 1,
    "opening_balances": 1,
}


def two_rows():
    return (
        row(1, deposit_paid=money(150_000), balance_owed=money(300_000)),
        row(2, email="tenant2@example.com"),
    )


def nothing_saved():
    return not (Building.objects.exists() or Tenant.objects.exists() or Lease.objects.exists())


@pytest.mark.django_db
def test_a_check_reports_what_would_be_made_and_saves_nothing(landlord):
    response = check(landlord.client, *two_rows())

    assert response.status_code == 200, response.json()
    body = response.json()
    assert body["valid"] is True
    assert body["counts"] == ALL_COUNTS
    first, second = body["rows"]
    assert (first["building"], first["unit"], first["tenant"]) == ("new", "new", "new")
    assert (second["building"], second["errors"]) == ("new", [])
    assert nothing_saved()
    assert not AuditEvent.objects.exists()


@pytest.mark.django_db
def test_saving_makes_every_record_of_every_row(landlord):
    response = save(landlord.client, *two_rows())

    assert response.status_code == 201, response.json()
    assert response.json() == {"counts": ALL_COUNTS}
    building = Building.objects.get()
    assert (building.name, building.address) == ("Kigali Heights", "KG 7 Ave, Kacyiru")
    assert sorted(Unit.objects.values_list("name", flat=True)) == ["A1", "A2"]
    lease = Lease.objects.get(unit__name="A1")
    assert lease.tenant.phone == "+250788123401"
    assert (lease.rent, lease.deposit) == (rwf(150_000), rwf(150_000))
    # A lease already running is billed from its next due day.
    assert lease.billing_starts_on == datetime.date(2027, 2, 5)
    deposit = DepositEntry.objects.get()
    assert (deposit.kind, deposit.entry_date) == ("received", datetime.date(2026, 6, 1))


@pytest.mark.django_db
def test_what_was_owed_before_is_an_opening_balance_kept_out_of_income(landlord):
    save(landlord.client, row(balance_owed=money(300_000), balance_due_date="2027-01-01"))

    balance = Invoice.objects.get(kind="opening_balance")
    assert (balance.amount, balance.due_date) == (rwf(300_000), datetime.date(2027, 1, 1))
    equity = LedgerLine.objects.get(account__code="opening_balances")
    assert equity.amount_hundredths == -30_000_000


@pytest.mark.django_db
def test_an_opening_balance_is_due_on_the_import_day_by_default(landlord):
    save(landlord.client, row(balance_owed=money(300_000)))

    assert Invoice.objects.get(kind="opening_balance").due_date == datetime.date(2027, 1, 6)


@pytest.mark.django_db
def test_the_import_is_audited_once_as_a_whole(landlord):
    save(landlord.client, *two_rows())

    event = AuditEvent.objects.get(action="tenants.imported")
    assert event.organisation_id == landlord.organisation.pk
    assert event.changes["tenants"] == [None, 2]
    assert AuditEvent.objects.filter(action="tenant.created").count() == 2


@pytest.mark.django_db
def test_one_row_not_valid_refuses_the_whole_import(landlord):
    response = save(landlord.client, row(1), row(2, rent=None))

    assert response.status_code == 400
    assert [(error["field"], error["code"]) for error in response.json()["errors"]] == [
        ("rows.1.rent", "required")
    ]
    assert nothing_saved()
    assert not AuditEvent.objects.exists()


@pytest.mark.django_db
def test_a_retried_import_is_saved_once(landlord):
    first = save(landlord.client, *two_rows(), key="import-7")
    again = save(landlord.client, *two_rows(), key="import-7")

    assert (first.status_code, again.status_code) == (201, 201)
    assert again.headers["Idempotent-Replayed"] == "true"
    assert Tenant.objects.count() == 2


@pytest.mark.django_db
def test_managers_import_and_staff_cannot(landlord, add_member, client_for, staff_client):
    manager = add_member(landlord.organisation, Role.MANAGER).user
    as_manager = client_for(manager, landlord.organisation)

    assert check(as_manager, row()).status_code == 200
    assert check(staff_client, row()).status_code == 403
    assert save(staff_client, row()).status_code == 403
    assert nothing_saved()


@pytest.mark.django_db
@pytest.mark.parametrize("rows", [[], [{}] * (MAX_IMPORT_ROWS + 1)])
def test_an_import_has_one_to_the_maximum_number_of_rows(landlord, rows):
    response = landlord.client.post(CHECK, {"rows": rows}, format="json")

    assert response.status_code == 400
    assert response.json()["errors"][0]["field"] == "rows"
