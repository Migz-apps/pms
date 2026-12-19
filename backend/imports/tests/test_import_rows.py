"""How rows find the records they belong to, and how their problems are reported: every
problem of a row at once, in the row's field names."""

import pytest

from imports.tests.conftest import check, errors_of, money, row, save
from tenancies.models import Lease, Tenant


@pytest.mark.django_db
def test_rows_use_the_buildings_and_units_already_there(landlord, make_building, make_unit):
    building = make_building(landlord.organisation)
    make_unit(building, name="A1")

    response = check(landlord.client, row(1, building_name="kigali heights"), row(2))

    first, second = response.json()["rows"]
    assert (first["building"], first["unit"]) == ("existing", "existing")
    assert (second["building"], second["unit"]) == ("existing", "new")
    assert response.json()["counts"]["buildings"] == 0


@pytest.mark.django_db
def test_a_row_can_name_the_building_chosen_by_the_landlord(landlord, make_building):
    chosen = make_building(landlord.organisation, name="Remera Flats")

    response = check(landlord.client, row(building=str(chosen.pk), building_name=None))

    assert response.json()["rows"][0]["building"] == "existing"


@pytest.mark.django_db
def test_a_unit_already_let_is_refused(landlord, make_building, make_unit, make_tenant, make_lease):
    unit = make_unit(make_building(landlord.organisation), name="A1")
    make_lease(unit, make_tenant(landlord.organisation, full_name="Someone Else"))

    response = check(landlord.client, row(1))

    assert errors_of(response) == [("unit_name", "unit_has_lease")]


@pytest.mark.django_db
def test_a_new_building_needs_an_address(landlord):
    response = check(landlord.client, row(building_address=None))

    assert errors_of(response) == [("building_address", "location_required")]


@pytest.mark.django_db
def test_two_buildings_with_the_name_must_be_told_apart(landlord, make_building):
    make_building(landlord.organisation)
    make_building(landlord.organisation)

    response = check(landlord.client, row())

    assert errors_of(response) == [("building_name", "building_name_ambiguous")]


@pytest.mark.django_db
def test_the_same_person_on_two_rows_is_one_tenant_with_two_leases(landlord):
    response = save(landlord.client, row(1), row(2, phone="0788123401", full_name="tenant 1"))

    assert response.status_code == 201, response.json()
    tenant = Tenant.objects.get()
    assert Lease.objects.filter(tenant=tenant).count() == 2


@pytest.mark.django_db
def test_a_second_row_says_which_row_made_its_tenant(landlord):
    response = check(landlord.client, row(1), row(2, phone="0788123401", full_name="Tenant 1"))

    second = response.json()["rows"][1]
    assert (second["tenant"], second["same_as_row"]) == ("same_as_row", 1)


@pytest.mark.django_db
def test_one_contact_for_two_names_in_the_file_is_refused(landlord):
    response = check(landlord.client, row(1), row(2, phone="0788123401"))

    assert errors_of(response, 1) == [("phone", "duplicate_in_import")]


@pytest.mark.django_db
def test_a_tenant_from_before_is_linked_only_when_the_landlord_chooses(landlord, make_tenant):
    known = make_tenant(landlord.organisation, email="aline@example.com")

    refused = check(landlord.client, row(email="Aline@example.com"))
    linked = check(landlord.client, row(tenant=str(known.pk)))

    assert errors_of(refused) == [("email", "tenant_exists")]
    assert refused.json()["rows"][0]["existing_tenant"] == str(known.pk)
    assert (linked.json()["valid"], linked.json()["rows"][0]["tenant"]) == (True, "existing")


@pytest.mark.django_db
def test_records_of_another_organisation_cannot_be_named(landlord, make_organisation):
    other, _ = make_organisation()
    stranger = Tenant.objects.create(organisation=other, full_name="Stranger")

    response = check(landlord.client, row(tenant=str(stranger.pk)))

    assert errors_of(response) == [("tenant", "does_not_exist")]


@pytest.mark.django_db
def test_every_problem_of_a_row_is_reported_at_once(landlord):
    response = check(
        landlord.client,
        row(full_name=None, phone="12", due_day=31, balance_owed=money(0)),
    )

    assert sorted(errors_of(response)) == [
        ("balance_owed", "amount_not_positive"),
        ("due_day", "max_value"),
        ("full_name", "required"),
        ("phone", "invalid_phone"),
    ]


@pytest.mark.django_db
def test_a_unit_type_is_needed_for_a_new_unit_and_a_size_for_an_office(landlord):
    response = check(landlord.client, row(1, unit_type=None), row(2, unit_type="office"))

    assert errors_of(response, 0) == [("unit_type", "required")]
    assert errors_of(response, 1) == [("size_m2", "required_for_unit_type")]
