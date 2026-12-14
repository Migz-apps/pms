import importlib

import pytest
from django.apps import apps

from organisations.models import TenantRequest
from tenancies.models import Tenant

migration = importlib.import_module("tenancies.migrations.0003_tenants_from_accepted_requests")


@pytest.mark.django_db
def test_accepted_requests_become_linked_tenant_records(make_organisation, make_user):
    organisation, _ = make_organisation()
    accepted = make_user(landlord=False, full_name="Aline", email="aline@example.com")
    waiting = make_user(landlord=False)
    TenantRequest.objects.create(
        user=accepted, organisation=organisation, status=TenantRequest.Status.ACCEPTED
    )
    TenantRequest.objects.create(user=waiting, organisation=organisation)

    migration.tenants_from_accepted_requests(apps, None)
    migration.tenants_from_accepted_requests(apps, None)  # Runs safely twice.

    tenant = Tenant.objects.get()
    assert (tenant.user, tenant.full_name, tenant.phone) == (accepted, "Aline", accepted.phone)
    assert tenant.email_fingerprint is not None
