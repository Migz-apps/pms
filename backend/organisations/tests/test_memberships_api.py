import pytest
from django.urls import reverse

from organisations.models import Membership, Role

LIST_URL = reverse("membership-list")


def detail_url(membership):
    return reverse("membership-detail", args=[membership.id])


@pytest.mark.django_db
def test_every_member_can_see_the_members(make_organisation, add_member, client_for):
    organisation, _ = make_organisation()
    staff = add_member(organisation, Role.STAFF)

    response = client_for(staff.user, organisation).get(LIST_URL)

    assert response.status_code == 200
    assert {m["role"] for m in response.json()["results"]} == {"owner", "staff"}


@pytest.mark.django_db
def test_staff_cannot_add_members(make_organisation, add_member, make_user, client_for):
    organisation, _ = make_organisation()
    staff = add_member(organisation, Role.STAFF)
    newcomer = make_user()

    response = client_for(staff.user, organisation).post(
        LIST_URL, {"identifier": newcomer.phone, "role": Role.STAFF}
    )

    assert response.status_code == 403


@pytest.mark.django_db
def test_manager_adds_a_member_by_phone_as_typed(
    make_organisation, add_member, make_user, client_for
):
    organisation, _ = make_organisation()
    manager = add_member(organisation, Role.MANAGER)
    newcomer = make_user(phone="+250788999111")

    response = client_for(manager.user, organisation).post(
        LIST_URL, {"identifier": "0788 999 111", "role": Role.STAFF}
    )

    assert response.status_code == 201
    assert response.json()["user"] == str(newcomer.id)
    assert Membership.objects.get(organisation=organisation, user=newcomer).role == Role.STAFF


@pytest.mark.django_db
def test_manager_adds_a_member_by_email(make_organisation, add_member, make_user, client_for):
    organisation, _ = make_organisation()
    manager = add_member(organisation, Role.MANAGER)
    make_user(phone=None, email="caretaker@example.com")

    response = client_for(manager.user, organisation).post(
        LIST_URL, {"identifier": "Caretaker@Example.com", "role": Role.STAFF}
    )

    assert response.status_code == 201


@pytest.mark.django_db
def test_unknown_account_cannot_be_added(make_organisation, client_for):
    organisation, owner = make_organisation()

    response = client_for(owner, organisation).post(
        LIST_URL, {"identifier": "nobody@example.com", "role": Role.STAFF}
    )

    assert response.status_code == 400
    assert response.json()["errors"][0]["field"] == "identifier"
    assert response.json()["errors"][0]["code"] == "user_not_found"


@pytest.mark.django_db
def test_a_member_cannot_be_added_twice(make_organisation, add_member, client_for):
    organisation, owner = make_organisation()
    staff = add_member(organisation, Role.STAFF)

    response = client_for(owner, organisation).post(
        LIST_URL, {"identifier": staff.user.phone, "role": Role.MANAGER}
    )

    assert response.status_code == 400


@pytest.mark.django_db
def test_only_owners_can_add_owners(make_organisation, add_member, make_user, client_for):
    organisation, owner = make_organisation()
    manager = add_member(organisation, Role.MANAGER)
    newcomer = make_user()
    payload = {"identifier": newcomer.phone, "role": Role.OWNER}

    assert client_for(manager.user, organisation).post(LIST_URL, payload).status_code == 403
    assert client_for(owner, organisation).post(LIST_URL, payload).status_code == 201


@pytest.mark.django_db
def test_manager_changes_a_staff_role(make_organisation, add_member, client_for):
    organisation, _ = make_organisation()
    manager = add_member(organisation, Role.MANAGER)
    staff = add_member(organisation, Role.STAFF)

    response = client_for(manager.user, organisation).patch(
        detail_url(staff), {"role": Role.MANAGER}
    )

    assert response.status_code == 200
    staff.refresh_from_db()
    assert staff.role == Role.MANAGER


@pytest.mark.django_db
def test_manager_cannot_change_or_remove_an_owner(make_organisation, add_member, client_for):
    organisation, owner = make_organisation()
    manager = add_member(organisation, Role.MANAGER)
    owner_membership = Membership.objects.get(organisation=organisation, user=owner)
    client = client_for(manager.user, organisation)

    assert client.patch(detail_url(owner_membership), {"role": Role.STAFF}).status_code == 403
    assert client.delete(detail_url(owner_membership)).status_code == 403


@pytest.mark.django_db
def test_last_owner_cannot_step_down_or_be_removed(make_organisation, client_for):
    organisation, owner = make_organisation()
    owner_membership = Membership.objects.get(organisation=organisation, user=owner)
    client = client_for(owner, organisation)

    assert client.patch(detail_url(owner_membership), {"role": Role.MANAGER}).status_code == 400
    assert client.delete(detail_url(owner_membership)).status_code == 400
    owner_membership.refresh_from_db()
    assert owner_membership.role == Role.OWNER


@pytest.mark.django_db
def test_an_owner_can_step_down_when_another_owner_remains(
    make_organisation, add_member, client_for
):
    organisation, owner = make_organisation()
    add_member(organisation, Role.OWNER)
    owner_membership = Membership.objects.get(organisation=organisation, user=owner)

    response = client_for(owner, organisation).patch(
        detail_url(owner_membership), {"role": Role.MANAGER}
    )

    assert response.status_code == 200


@pytest.mark.django_db
def test_manager_removes_staff(make_organisation, add_member, client_for):
    organisation, _ = make_organisation()
    manager = add_member(organisation, Role.MANAGER)
    staff = add_member(organisation, Role.STAFF)

    response = client_for(manager.user, organisation).delete(detail_url(staff))

    assert response.status_code == 204
    assert not Membership.objects.filter(pk=staff.pk).exists()


@pytest.mark.django_db
def test_memberships_cannot_be_replaced(make_organisation, add_member, client_for):
    organisation, owner = make_organisation()
    staff = add_member(organisation, Role.STAFF)

    response = client_for(owner, organisation).put(detail_url(staff), {"role": Role.MANAGER})

    assert response.status_code == 405
