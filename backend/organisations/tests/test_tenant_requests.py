import pytest
from django.urls import reverse

from organisations.models import Role, TenantRequest
from organisations.roles import ROLE_PERMISSIONS, Permission

FIND_URL = reverse("find-landlord")
SEND_URL = reverse("my-tenant-request-list")
INCOMING_URL = reverse("tenant-request-list")
Status = TenantRequest.Status


@pytest.fixture
def renter(make_user):
    return make_user(landlord=False, full_name="Eric")


def send_request(client, organisation, message="Flat 3"):
    return client.post(
        SEND_URL, {"organisation": str(organisation.id), "message": message}, format="json"
    )


@pytest.mark.django_db
def test_a_renter_finds_their_landlord_by_phone(make_organisation, renter, client_for):
    organisation, owner = make_organisation("Kigali Homes")

    response = client_for(renter).post(FIND_URL, {"identifier": owner.phone}, format="json")

    assert response.status_code == 200
    assert response.json() == [{"id": str(organisation.id), "name": "Kigali Homes"}]


@pytest.mark.django_db
def test_ordinary_accounts_are_not_revealed(make_user, renter, client_for):
    other = make_user(landlord=False)

    response = client_for(renter).post(FIND_URL, {"identifier": other.phone}, format="json")
    unknown = client_for(renter).post(FIND_URL, {"identifier": "+250722999999"}, format="json")

    assert response.status_code == unknown.status_code == 404
    assert response.json()["code"] == unknown.json()["code"] == "landlord_not_found"


@pytest.mark.django_db
def test_the_landlord_accepts_a_request(make_organisation, renter, client_for):
    organisation, owner = make_organisation()
    send_request(client_for(renter), organisation)
    landlord = client_for(owner, organisation)

    incoming = landlord.get(INCOMING_URL, {"status": "pending"}).json()["results"]
    assert [(r["full_name"], r["message"]) for r in incoming] == [("Eric", "Flat 3")]
    response = landlord.post(reverse("tenant-request-accept", args=[incoming[0]["id"]]))

    assert response.json()["status"] == "accepted"
    roles = client_for(renter).get(reverse("my-roles")).json()["roles"]
    assert [(r["portal"], r["organisation"]["id"]) for r in roles] == [
        ("tenant", str(organisation.id))
    ]


@pytest.mark.django_db
def test_a_declined_request_gives_no_access(make_organisation, renter, client_for):
    organisation, owner = make_organisation()
    send_request(client_for(renter), organisation)
    request_id = TenantRequest.objects.get().pk

    client_for(owner, organisation).post(reverse("tenant-request-decline", args=[request_id]))

    assert TenantRequest.objects.get().status == Status.DECLINED
    assert client_for(renter).get(reverse("my-roles")).json()["roles"] == []
    # Declined requests do not block asking again later.
    assert send_request(client_for(renter), organisation).status_code == 201


@pytest.mark.django_db
def test_staff_cannot_see_or_answer_requests(make_organisation, add_member, renter, client_for):
    organisation, _owner = make_organisation()
    staff = add_member(organisation, Role.STAFF)
    send_request(client_for(renter), organisation)
    request_id = TenantRequest.objects.get().pk
    client = client_for(staff.user, organisation)

    assert client.get(INCOMING_URL).status_code == 403
    assert client.post(reverse("tenant-request-accept", args=[request_id])).status_code == 403


@pytest.mark.django_db
def test_requests_of_another_organisation_are_not_found(make_organisation, renter, client_for):
    organisation, _owner = make_organisation()
    other, other_owner = make_organisation("Other")
    send_request(client_for(renter), organisation)
    request_id = TenantRequest.objects.get().pk

    response = client_for(other_owner, other).post(
        reverse("tenant-request-accept", args=[request_id])
    )

    assert response.status_code == 404


@pytest.mark.django_db
def test_one_open_request_per_landlord(make_organisation, renter, client_for):
    organisation, _owner = make_organisation()
    send_request(client_for(renter), organisation)

    response = send_request(client_for(renter), organisation)

    assert response.status_code == 400
    assert response.json()["errors"][0]["code"] == "tenant_request_exists"


@pytest.mark.django_db
def test_a_renter_can_withdraw_a_waiting_request(make_organisation, renter, client_for):
    organisation, _owner = make_organisation()
    request_id = send_request(client_for(renter), organisation).json()["id"]

    response = client_for(renter).post(reverse("my-tenant-request-withdraw", args=[request_id]))

    assert response.json()["status"] == "withdrawn"


@pytest.mark.django_db
def test_members_cannot_ask_to_be_tenants_of_their_organisation(make_organisation, client_for):
    organisation, owner = make_organisation()

    response = send_request(client_for(owner), organisation)

    assert response.json()["errors"][0]["code"] == "already_member"


def test_the_permissions_table():
    assert ROLE_PERMISSIONS[Role.OWNER] == frozenset(Permission)
    assert Permission.GIVE_OWNER_ROLE not in ROLE_PERMISSIONS[Role.MANAGER]
    assert Permission.DECIDE_TENANT_REQUESTS in ROLE_PERMISSIONS[Role.MANAGER]
    assert ROLE_PERMISSIONS[Role.STAFF] == frozenset({Permission.VIEW_ORGANISATION})


@pytest.mark.django_db
def test_a_landlord_is_found_by_the_number_as_people_type_it(make_organisation, renter, client_for):
    organisation, owner = make_organisation()
    national = "0" + owner.phone.removeprefix("+250")

    response = client_for(renter).post(FIND_URL, {"identifier": national}, format="json")

    assert [o["id"] for o in response.json()] == [str(organisation.id)]


@pytest.mark.django_db
def test_your_own_organisations_are_not_offered(make_organisation, add_member, client_for):
    organisation, owner = make_organisation()
    manager = add_member(organisation, Role.MANAGER).user

    response = client_for(manager).post(FIND_URL, {"identifier": owner.phone}, format="json")

    assert response.status_code == 400
    assert response.json()["errors"][0]["code"] == "already_member"
