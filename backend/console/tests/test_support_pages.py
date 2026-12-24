"""Support search and the pages of a person and a building: contacts stay mostly hidden, and
showing one in full is audited."""

import pytest
from django.urls import reverse

from accounts.models import DeviceToken, User
from audit import actions
from audit.models import AuditEvent
from console.tests.conftest import console_client
from countries.models import Country
from organisations.models import Membership, Organisation, Role
from properties.models import Building, Unit

pytestmark = pytest.mark.django_db

SEARCH = reverse("console-search")


@pytest.fixture
def support(make_member):
    return console_client(make_member())


@pytest.fixture
def landlord_account():
    user = User.objects.create_user(phone="+250788340001", full_name="Jeanne Mukamana")
    organisation = Organisation.objects.create(name="Kacyiru Homes", country_id="RW")
    Membership.objects.create(organisation=organisation, user=user, role=Role.OWNER)
    building = Building.objects.create(
        organisation=organisation, name="Kacyiru Flats", address="KG 7 Ave"
    )
    Unit.objects.create(organisation=organisation, building=building, name="A1", unit_type="room")
    return user


def test_people_are_found_by_part_of_their_name(support, landlord_account):
    found = support.get(SEARCH, {"q": "mukam"}).json()

    assert [person["full_name"] for person in found["people"]] == ["Jeanne Mukamana"]
    assert found["people"][0]["contact"] == "+250******001"
    event = AuditEvent.objects.get(action=actions.SUPPORT_SEARCHED)
    assert event.changes == {"kind": [None, "text"]}


def test_people_are_found_by_their_full_phone_number_only(support, landlord_account):
    by_number = support.get(SEARCH, {"q": "0788 340 001"}).json()
    by_part = support.get(SEARCH, {"q": "340001"}).json()

    assert [person["id"] for person in by_number["people"]] == [str(landlord_account.pk)]
    assert by_part["people"] == []
    kinds = AuditEvent.objects.filter(action=actions.SUPPORT_SEARCHED).values_list(
        "changes", flat=True
    )
    assert "0788" not in str(list(kinds))


def test_buildings_are_found_by_name(support, landlord_account):
    found = support.get(SEARCH, {"q": "kacyiru"}).json()

    assert [building["name"] for building in found["buildings"]] == ["Kacyiru Flats"]


def test_a_search_needs_two_characters(support):
    assert support.get(SEARCH, {"q": " a "}).status_code == 400


def test_a_persons_page_shows_their_roles_and_devices(support, landlord_account):
    device, _ = DeviceToken.objects.create(user=landlord_account, device_name="Galaxy A23")
    device.app_platform, device.app_version, device.app_build = "android", "0.2.0", 7
    device.save()

    page = support.get(reverse("console-person", args=[landlord_account.pk])).json()

    assert page["memberships"][0]["organisation"]["name"] == "Kacyiru Homes"
    assert page["memberships"][0]["role"] == "owner"
    assert page["devices"][0]["name"] == "Galaxy A23"
    assert page["devices"][0]["app_version"] == "0.2.0"
    assert "+250788340001" not in str(page)


def test_showing_a_contact_in_full_is_audited(support, landlord_account):
    response = support.post(reverse("console-contact", args=[landlord_account.pk]))

    assert response.json() == {"phone": "+250788340001", "email": None}
    event = AuditEvent.objects.get(action=actions.CONTACT_SHOWN)
    assert event.target_id == str(landlord_account.pk)


def test_a_buildings_page_shows_its_units_and_managers(support, landlord_account):
    building = Building.objects.get(name="Kacyiru Flats", address="KG 7 Ave")

    page = support.get(reverse("console-building", args=[building.pk])).json()

    assert (page["units"], page["units_let"]) == (1, 0)
    assert page["managers"] == [
        {"id": str(landlord_account.pk), "full_name": "Jeanne Mukamana", "role": "owner"}
    ]


def test_unknown_records_are_not_found(support):
    missing = "0193f0e4-0000-7000-8000-000000000000"

    assert support.get(reverse("console-person", args=[missing])).status_code == 404
    assert support.get(reverse("console-building", args=[missing])).status_code == 404


def test_query_count_of_a_search(support, django_assert_num_queries):
    country = Country.objects.get(pk="RW")
    for number in range(3):
        organisation = Organisation.objects.create(name=f"Rwanda Homes {number}", country=country)
        User.objects.create_user(phone=f"+25078834010{number}", full_name=f"Rwanda {number}")
        Building.objects.create(
            organisation=organisation, name=f"Rwanda House {number}", address="KN 3 Rd"
        )

    # Session, account, member, the audit record, the four lists, then the session renewal.
    with django_assert_num_queries(11):
        response = support.get(SEARCH, {"q": "rwanda"})

    assert len(response.json()["people"]) == 3
    assert len(response.json()["buildings"]) == 3
