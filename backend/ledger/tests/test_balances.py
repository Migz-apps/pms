import pytest
from django.urls import reverse

from ledger.balances import balances, deposit_held
from ledger.tests.conftest import post_deposit, rwf

URL = reverse("balance-list")


@pytest.fixture
def two_buildings(landlord, lease, make_building, make_unit, make_tenant, make_lease):
    """`lease` in the first building, two more leases in a second building."""
    second = make_building(landlord.organisation, name="Remera Flats")
    others = [
        make_lease(
            make_unit(second, name=f"B{number}"),
            make_tenant(landlord.organisation, full_name=f"Tenant {number}"),
        )
        for number in (1, 2)
    ]
    post_deposit(lease, 300_000)
    post_deposit(lease, 50_000, kind="deduction")
    post_deposit(others[0], 200_000)
    post_deposit(others[1], 100_000)
    post_deposit(others[1], 100_000, kind="refund")
    return lease, others


def held_by(organisation, by):
    return {str(row["group"]): row["deposit_held"] for row in balances(organisation, by)}


@pytest.mark.django_db
def test_deposits_held_per_tenant_unit_building_and_organisation(landlord, two_buildings):
    lease, (b1, b2) = two_buildings
    organisation = landlord.organisation

    assert held_by(organisation, "tenant") == {
        str(lease.tenant_id): 250_000_00,
        str(b1.tenant_id): 200_000_00,
        str(b2.tenant_id): 0,
    }
    assert held_by(organisation, "unit")[str(b1.unit_id)] == 200_000_00
    assert held_by(organisation, "building") == {
        str(lease.unit.building_id): 250_000_00,
        str(b1.unit.building_id): 200_000_00,
    }
    assert held_by(organisation, "organisation") == {str(organisation.pk): 450_000_00}
    assert deposit_held(lease) == rwf(250_000)
    assert {row["owed"] for row in balances(organisation, "tenant")} == {0}


@pytest.mark.django_db
def test_balances_stay_inside_the_organisation(landlord, two_buildings, make_organisation):
    other, _ = make_organisation(name="Other homes")

    assert list(balances(other, "organisation")) == []


@pytest.mark.django_db
def test_the_balances_api(landlord, two_buildings):
    lease, _ = two_buildings

    response = landlord.client.get(URL, {"by": "tenant"})

    assert response.status_code == 200, response.json()
    rows = {row["id"]: row for row in response.json()["results"]}
    assert rows[str(lease.tenant_id)] == {
        "id": str(lease.tenant_id),
        "owed": {"amount": "0.00", "currency": "RWF"},
        "deposit_held": {"amount": "250000.00", "currency": "RWF"},
    }


@pytest.mark.django_db
def test_the_balances_api_pages_through_every_row(landlord, two_buildings):
    seen, cursor_url = [], f"{URL}?by=tenant&page_size=1"
    while cursor_url:
        page = landlord.client.get(cursor_url).json()
        seen += [row["id"] for row in page["results"]]
        cursor_url = page["next"]

    assert len(seen) == 3
    assert seen == sorted(seen)


@pytest.mark.django_db
def test_balances_need_a_grouping(landlord):
    response = landlord.client.get(URL, {"by": "floor"})

    assert response.status_code == 400
    assert response.json()["errors"][0]["code"] == "invalid"


@pytest.mark.django_db
def test_staff_cannot_see_balances(staff_client):
    response = staff_client.get(URL, {"by": "tenant"})

    assert response.status_code == 403
    assert response.json()["code"] == "role_not_allowed"
