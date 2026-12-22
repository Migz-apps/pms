"""Query counts of the repair lists, measured with three repairs: a query made once per row
shows up as a higher count."""

import pytest
from django.urls import reverse

from maintenance.models import RepairRequest
from maintenance.tests.conftest import REPORT, act

ROWS = 3


@pytest.fixture
def repairs(renter, lease, landlord, client_for):
    tenant = client_for(renter)
    for number in range(ROWS):
        body = {"lease": str(lease.pk), "category": "water", "description": f"Leak {number}"}
        tenant.post(REPORT, body, format="json")
    for repair in RepairRequest.objects.all():
        act(landlord.client, repair, "assigned", worker_name="Claude")


@pytest.mark.django_db
@pytest.mark.parametrize(
    ("name", "queries"),
    [("repair-list", 2), ("repair-update-list", 2), ("repair-photo-list", 2)],
)
def test_member_lists(repairs, landlord, django_assert_num_queries, name, queries):
    with django_assert_num_queries(queries):
        response = landlord.client.get(reverse(name))
    assert response.status_code == 200


@pytest.mark.django_db
def test_tenant_list(repairs, renter, landlord, client_for, django_assert_num_queries):
    client = client_for(renter)
    with django_assert_num_queries(3):
        response = client.get(reverse("my-repair-list"), {"organisation": landlord.organisation.pk})
    assert len(response.json()["results"]) == ROWS
