import pytest
from django.urls import reverse
from rest_framework.test import APIClient

from countries.models import Country
from organisations.models import Membership, Role

LIST_URL = reverse("organisation-list")


def detail_url(organisation):
    return reverse("organisation-detail", args=[organisation.id])


@pytest.mark.django_db
def test_signed_out_callers_are_refused():
    # 401 (not signed in), so the app knows to sign in again.
    assert APIClient().get(LIST_URL).status_code == 401


@pytest.mark.django_db
def test_creating_an_organisation_makes_the_caller_its_owner(make_user, client_for):
    user = make_user()

    response = client_for(user).post(LIST_URL, {"name": "Nyarutarama Flats", "country": "RW"})

    assert response.status_code == 201
    body = response.json()
    assert body["name"] == "Nyarutarama Flats"
    assert body["country"] == "RW"
    assert body["role"] == "owner"
    membership = Membership.objects.get(organisation_id=body["id"])
    assert membership.user == user
    assert membership.role == Role.OWNER


@pytest.mark.django_db
def test_unknown_country_is_refused(make_user, client_for):
    response = client_for(make_user()).post(LIST_URL, {"name": "Flats", "country": "ZZ"})

    assert response.status_code == 400


@pytest.mark.django_db
def test_list_shows_only_my_organisations(make_organisation, client_for):
    mine, owner = make_organisation("Mine")
    make_organisation("Someone else's")

    response = client_for(owner).get(LIST_URL)

    assert [org["id"] for org in response.json()["results"]] == [str(mine.id)]


@pytest.mark.django_db
def test_list_shows_my_role_in_each(make_organisation, add_member, make_user, client_for):
    user = make_user()
    first, _ = make_organisation("First")
    second, _ = make_organisation("Second")
    add_member(first, Role.STAFF, user=user)
    add_member(second, Role.MANAGER, user=user)

    response = client_for(user).get(LIST_URL)

    roles = {org["name"]: org["role"] for org in response.json()["results"]}
    assert roles == {"First": "staff", "Second": "manager"}


@pytest.mark.django_db
def test_another_organisation_is_not_found(make_organisation, client_for):
    _, owner = make_organisation("Mine")
    other, _ = make_organisation("Other")

    client = client_for(owner)

    assert client.get(detail_url(other)).status_code == 404
    assert client.patch(detail_url(other), {"name": "Taken"}).status_code == 404


@pytest.mark.django_db
@pytest.mark.parametrize("role", [Role.OWNER, Role.MANAGER])
def test_owners_and_managers_can_rename(role, make_organisation, add_member, client_for):
    organisation, _ = make_organisation()
    member = add_member(organisation, role)

    response = client_for(member.user).patch(detail_url(organisation), {"name": "New name"})

    assert response.status_code == 200
    organisation.refresh_from_db()
    assert organisation.name == "New name"


@pytest.mark.django_db
def test_staff_cannot_rename(make_organisation, add_member, client_for):
    organisation, _ = make_organisation()
    staff = add_member(organisation, Role.STAFF)

    response = client_for(staff.user).patch(detail_url(organisation), {"name": "New name"})

    assert response.status_code == 403


@pytest.mark.django_db
def test_country_cannot_change(make_organisation, client_for):
    organisation, owner = make_organisation()
    rwanda = organisation.country
    Country.objects.create(
        code="KE",
        name="Kenya",
        currency="KES",
        calling_code="254",
        national_number_length=9,
        mobile_prefixes=["7"],
        languages=["en"],
        default_language="en",
        timezone="Africa/Nairobi",
    )

    response = client_for(owner).patch(detail_url(organisation), {"country": "KE"})

    assert response.status_code == 400
    assert response.json()["errors"][0]["field"] == "country"
    assert response.json()["errors"][0]["code"] == "immutable"
    organisation.refresh_from_db()
    assert organisation.country == rwanda


@pytest.mark.django_db
def test_organisations_cannot_be_replaced_or_deleted(make_organisation, client_for):
    organisation, owner = make_organisation()
    client = client_for(owner)

    assert client.put(detail_url(organisation), {"name": "X", "country": "RW"}).status_code == 405
    assert client.delete(detail_url(organisation)).status_code == 405
