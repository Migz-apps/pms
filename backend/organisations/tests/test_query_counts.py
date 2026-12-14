"""Query counts of list endpoints, measured with three rows: a query made once per row
shows up as a higher count, so a slow pattern fails here before it reaches users."""

import pytest
from django.urls import reverse

from organisations.models import LandlordApplication, Membership, Role, TenantRequest
from tenancies.models import Tenant

ROWS = 3


@pytest.fixture
def owner_of_three(make_organisation):
    """The owner of three organisations; returns (one of them, owner)."""
    organisation, owner = make_organisation()
    for number in range(ROWS - 1):
        other, _ = make_organisation(name=f"Homes {number}")
        Membership.objects.create(organisation=other, user=owner, role=Role.OWNER)
    return organisation, owner


@pytest.mark.django_db
def test_organisations_list(owner_of_three, client_for, django_assert_num_queries):
    _, owner = owner_of_three

    with django_assert_num_queries(1):
        response = client_for(owner).get(reverse("organisation-list"))

    assert len(response.json()["results"]) == ROWS


@pytest.mark.django_db
def test_memberships_list(make_organisation, add_member, client_for, django_assert_num_queries):
    organisation, owner = make_organisation()
    for _ in range(ROWS):
        add_member(organisation, Role.STAFF)

    with django_assert_num_queries(2):
        response = client_for(owner, organisation).get(reverse("membership-list"))

    assert len(response.json()["results"]) == ROWS + 1


@pytest.mark.django_db
def test_landlord_applications_list(make_user, client_for, django_assert_num_queries):
    applicant = make_user(landlord=False)
    for number in range(ROWS):
        LandlordApplication.objects.create(
            user=applicant,
            organisation_name=f"Homes {number}",
            unit_count=1,
            area="Kigali",
            status=LandlordApplication.Status.REJECTED,
        )

    with django_assert_num_queries(1):
        response = client_for(applicant).get(reverse("landlord-application-list"))

    assert len(response.json()["results"]) == ROWS


@pytest.fixture
def tenant_of_three(make_user, make_organisation):
    """Someone accepted as a tenant by three landlords."""
    tenant = make_user(landlord=False)
    for number in range(ROWS):
        organisation, _ = make_organisation(name=f"Landlord {number}")
        TenantRequest.objects.create(
            user=tenant, organisation=organisation, status=TenantRequest.Status.ACCEPTED
        )
        Tenant.objects.create(organisation=organisation, user=tenant, full_name="Aline")
    return tenant


@pytest.mark.django_db
def test_my_tenant_requests_list(tenant_of_three, client_for, django_assert_num_queries):
    with django_assert_num_queries(1):
        response = client_for(tenant_of_three).get(reverse("my-tenant-request-list"))

    assert len(response.json()["results"]) == ROWS


@pytest.mark.django_db
def test_incoming_tenant_requests_list(
    make_organisation, make_user, client_for, django_assert_num_queries
):
    organisation, owner = make_organisation()
    for _ in range(ROWS):
        TenantRequest.objects.create(user=make_user(landlord=False), organisation=organisation)

    with django_assert_num_queries(2):
        response = client_for(owner, organisation).get(reverse("tenant-request-list"))

    assert len(response.json()["results"]) == ROWS


@pytest.mark.django_db
def test_my_roles_as_owner(owner_of_three, client_for, django_assert_num_queries):
    _, owner = owner_of_three

    with django_assert_num_queries(3):
        response = client_for(owner).get(reverse("my-roles"))

    assert len(response.json()["roles"]) == ROWS


@pytest.mark.django_db
def test_my_roles_as_tenant(tenant_of_three, client_for, django_assert_num_queries):
    with django_assert_num_queries(3):
        response = client_for(tenant_of_three).get(reverse("my-roles"))

    assert len(response.json()["roles"]) == ROWS


@pytest.mark.django_db
def test_find_landlord(owner_of_three, make_user, client_for, django_assert_num_queries):
    _, landlord = owner_of_three
    tenant = make_user(landlord=False)

    # The phone rules, the landlord's account, their organisations, the caller's own.
    with django_assert_num_queries(4):
        response = client_for(tenant).post(
            reverse("find-landlord"), {"identifier": landlord.phone}, format="json"
        )

    assert len(response.json()) == ROWS
