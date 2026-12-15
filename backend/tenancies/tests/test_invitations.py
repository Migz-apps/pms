from datetime import timedelta

import pytest
from django.urls import reverse
from django.utils import timezone

from tenancies.invitations import CODE_LENGTH, WRONG_TRIES_PER_HOUR
from tenancies.models import TenantInvitation

CREATE = reverse("tenant-invitation-list")
REDEEM = reverse("redeem-invitation")


@pytest.fixture
def renter(make_user, client_for):
    user = make_user(landlord=False)
    return user, client_for(user)


def invite(landlord, tenant):
    return landlord.client.post(CREATE, {"tenant": str(tenant.pk)}, format="json")


@pytest.mark.django_db
def test_a_code_joins_the_tenant_to_their_landlord(landlord, tenant, renter):
    user, client = renter
    created = invite(landlord, tenant)
    code = created.json()["code"]

    # As people read it out and type it: any case, with a dash.
    response = client.post(REDEEM, {"code": f"{code[:4].lower()}-{code[4:]}"}, format="json")

    assert created.status_code == 201
    assert len(code) == CODE_LENGTH
    assert response.status_code == 200, response.json()
    tenant.refresh_from_db()
    assert tenant.user == user
    roles = client.get(reverse("my-roles")).json()["roles"]
    assert [(role["portal"], role["organisation"]["name"]) for role in roles] == [
        ("tenant", "Kigali Homes")
    ]


@pytest.mark.django_db
def test_only_a_hash_of_the_code_is_stored(landlord, tenant):
    code = invite(landlord, tenant).json()["code"]

    invitation = TenantInvitation.objects.get()
    assert code not in invitation.code_hash


@pytest.mark.django_db
def test_a_code_works_once(landlord, tenant, renter, make_user, client_for):
    code = invite(landlord, tenant).json()["code"]
    renter[1].post(REDEEM, {"code": code}, format="json")

    other = client_for(make_user(landlord=False))
    response = other.post(REDEEM, {"code": code}, format="json")

    assert response.status_code == 400
    assert response.json()["errors"][0]["code"] == "invalid_invitation"


@pytest.mark.django_db
def test_an_expired_code_does_not_work(landlord, tenant, renter):
    code = invite(landlord, tenant).json()["code"]
    TenantInvitation.objects.update(expires_at=timezone.now() - timedelta(minutes=1))

    response = renter[1].post(REDEEM, {"code": code}, format="json")

    assert response.status_code == 400


@pytest.mark.django_db
def test_a_new_code_replaces_the_old_one(landlord, tenant, renter):
    old = invite(landlord, tenant).json()["code"]
    new = invite(landlord, tenant).json()["code"]

    assert renter[1].post(REDEEM, {"code": old}, format="json").status_code == 400
    assert renter[1].post(REDEEM, {"code": new}, format="json").status_code == 200


@pytest.mark.django_db
def test_a_cancelled_code_does_not_work(landlord, tenant, renter):
    created = invite(landlord, tenant).json()
    landlord.client.delete(reverse("tenant-invitation-detail", args=[created["id"]]))

    response = renter[1].post(REDEEM, {"code": created["code"]}, format="json")

    assert response.status_code == 400


@pytest.mark.django_db
def test_wrong_codes_are_limited(renter):
    client = renter[1]
    for _ in range(WRONG_TRIES_PER_HOUR):
        assert client.post(REDEEM, {"code": "AAAAAAAA"}, format="json").status_code == 400

    response = client.post(REDEEM, {"code": "AAAAAAAA"}, format="json")

    assert response.status_code == 429
    assert "Retry-After" in response


@pytest.mark.django_db
def test_no_code_for_a_tenant_who_already_uses_the_app(landlord, tenant, make_user):
    tenant.user = make_user(landlord=False)
    tenant.save()

    response = invite(landlord, tenant)

    assert response.status_code == 400
    assert response.json()["errors"][0]["code"] == "already_linked"


@pytest.mark.django_db
def test_staff_cannot_invite(staff_client, tenant):
    response = staff_client.post(CREATE, {"tenant": str(tenant.pk)}, format="json")

    assert response.status_code == 403
