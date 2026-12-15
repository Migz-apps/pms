import pytest
from django.urls import reverse

from accounts.deletion import complete_deletion
from organisations.models import TenantRequest
from tenancies.models import Tenant


@pytest.fixture
def asking(landlord, make_user, client_for):
    """Someone asked to join the landlord as a tenant; returns (request, their client)."""
    user = make_user(landlord=False, full_name="Aline Uwase")
    tenant_request = TenantRequest.objects.create(user=user, organisation=landlord.organisation)
    return tenant_request, client_for(user)


def accept(landlord, tenant_request, **body):
    return landlord.client.post(
        reverse("tenant-request-accept", args=[tenant_request.pk]), body, format="json"
    )


@pytest.mark.django_db
def test_accepting_creates_a_linked_tenant_record(landlord, asking):
    tenant_request, client = asking

    response = accept(landlord, tenant_request)

    assert response.status_code == 200, response.json()
    tenant = Tenant.objects.get()
    assert (tenant.user, tenant.full_name) == (tenant_request.user, "Aline Uwase")
    assert tenant.phone == tenant_request.user.phone
    assert client.get(reverse("my-roles")).json()["roles"][0]["portal"] == "tenant"


@pytest.mark.django_db
def test_accepting_can_link_the_landlords_existing_record(landlord, asking, make_tenant):
    tenant_request, _ = asking
    existing = make_tenant(landlord.organisation, full_name="Aline (flat A1)")

    response = accept(landlord, tenant_request, tenant=str(existing.pk))

    assert response.status_code == 200
    existing.refresh_from_db()
    assert existing.user == tenant_request.user
    assert Tenant.objects.count() == 1


@pytest.mark.django_db
def test_a_failed_link_leaves_the_request_waiting(landlord, asking, make_tenant, make_user):
    tenant_request, _ = asking
    taken = make_tenant(landlord.organisation, user=make_user(landlord=False))

    response = accept(landlord, tenant_request, tenant=str(taken.pk))

    assert response.status_code == 400
    assert response.json()["errors"][0]["code"] == "already_linked"
    tenant_request.refresh_from_db()
    assert tenant_request.status == TenantRequest.Status.PENDING


@pytest.mark.django_db
def test_a_record_with_the_same_number_is_linked_not_duplicated(landlord, asking, make_tenant):
    tenant_request, _ = asking
    make_tenant(landlord.organisation, phone=tenant_request.user.phone)

    response = accept(landlord, tenant_request)

    assert response.status_code == 400
    assert response.json()["errors"][0]["code"] == "contact_taken"


@pytest.mark.django_db
def test_deleting_the_account_keeps_the_landlords_record(landlord, asking):
    tenant_request, _ = asking
    accept(landlord, tenant_request)

    assert complete_deletion(tenant_request.user)

    tenant = Tenant.objects.get()
    assert tenant.user is None
    assert tenant.full_name == "Aline Uwase"
