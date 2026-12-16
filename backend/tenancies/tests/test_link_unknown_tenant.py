import uuid

import pytest

from organisations.models import TenantRequest
from tenancies.models import Tenant
from tenancies.tests.test_linking import accept


@pytest.mark.django_db
def test_linking_a_tenant_the_server_does_not_have_asks_to_wait_for_sync(landlord, make_user):
    """Such as a tenant made offline whose creation has not reached the server yet."""
    user = make_user(landlord=False, full_name="Aline Uwase")
    tenant_request = TenantRequest.objects.create(user=user, organisation=landlord.organisation)

    response = accept(landlord, tenant_request, tenant=str(uuid.uuid4()))

    assert response.status_code == 400
    assert response.json()["errors"][0]["code"] == "does_not_exist"
    tenant_request.refresh_from_db()
    assert tenant_request.status == TenantRequest.Status.PENDING
    assert not Tenant.objects.filter(user=user).exists()
