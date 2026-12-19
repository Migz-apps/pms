"""Building announcements: written by owners and managers, received by the tenants of the
building who have an account and a running lease there."""

import pytest
from django.urls import reverse

from audit.models import AuditEvent
from notifications.kinds import Kind
from notifications.models import Announcement
from notifications.tests.conftest import inbox

LIST = reverse("announcement-list")
RECIPIENTS = reverse("announcement-recipients")


@pytest.fixture
def two_buildings(landlord, make_user, make_building, make_unit, make_tenant, make_lease):
    """Kigali Heights and Remera Flats, each with a tenant who has an account; Remera Flats
    also has a tenant without one and an ended lease. Returns (heights, remera, people)."""
    heights = make_building(landlord.organisation, name="Kigali Heights")
    remera = make_building(landlord.organisation, name="Remera Flats")
    people = {}
    for building, name in ((heights, "Aline"), (remera, "Eric")):
        user = make_user(landlord=False, full_name=name)
        tenant = make_tenant(landlord.organisation, full_name=name, user=user)
        make_lease(make_unit(building), tenant)
        people[name] = user
    make_lease(make_unit(remera, name="B2"), make_tenant(landlord.organisation, full_name="Jean"))
    former = make_user(landlord=False)
    old = make_tenant(landlord.organisation, full_name="Former", user=former)
    make_lease(make_unit(remera, name="C3"), old, ended_on="2026-12-01")
    people["Former"] = former
    return heights, remera, people


def announce(client, building=None, key="announce-1", **fields):
    body = {"title": "Water cut", "body": "No water on Saturday from 8 to 12.", **fields}
    if building is not None:
        body["building"] = str(building.pk)
    return client.post(LIST, body, format="json", HTTP_IDEMPOTENCY_KEY=key)


@pytest.mark.django_db
def test_an_announcement_reaches_the_tenants_of_its_building(landlord, two_buildings):
    _, remera, people = two_buildings

    response = announce(landlord.client, remera)

    assert response.status_code == 201, response.json()
    assert response.json()["recipient_count"] == 1
    (received,) = inbox(people["Eric"], Kind.ANNOUNCEMENT)
    assert received.values["title"] == "Water cut"
    assert received.values["building_name"] == "Remera Flats"
    assert inbox(people["Aline"]) == inbox(people["Former"]) == []
    assert AuditEvent.objects.filter(action="announcement.sent").count() == 1


@pytest.mark.django_db
def test_without_a_building_every_building_hears_it(landlord, two_buildings):
    _, _, people = two_buildings

    response = announce(landlord.client)

    assert response.json()["all_buildings"] is True
    assert len(inbox(people["Aline"])) == len(inbox(people["Eric"])) == 1


@pytest.mark.django_db
def test_sending_again_with_the_same_key_sends_once(landlord, two_buildings):
    _, remera, people = two_buildings

    announce(landlord.client, remera)
    announce(landlord.client, remera)

    assert Announcement.objects.count() == 1
    assert len(inbox(people["Eric"])) == 1


@pytest.mark.django_db
def test_the_landlord_sees_how_many_it_will_reach_first(landlord, two_buildings):
    heights, _, _ = two_buildings

    assert landlord.client.get(RECIPIENTS).json() == {"count": 2}
    assert landlord.client.get(RECIPIENTS, {"building": str(heights.pk)}).json() == {"count": 1}


@pytest.mark.django_db
def test_an_announcement_needs_a_title_and_a_message(landlord, two_buildings):
    response = announce(landlord.client, title="  ", body="")

    assert response.status_code == 400
    assert {error["field"] for error in response.json()["errors"]} >= {"title", "body"}


@pytest.mark.django_db
def test_staff_cannot_send_or_list_announcements(staff_client):
    assert announce(staff_client).status_code == 403
    assert staff_client.get(LIST).status_code == 403


@pytest.mark.django_db
def test_another_landlords_building_is_refused(landlord, make_organisation, make_building):
    other, _ = make_organisation(name="Other Homes")

    response = announce(landlord.client, make_building(other))

    assert response.status_code == 400
    assert [error["field"] for error in response.json()["errors"]] == ["building"]
