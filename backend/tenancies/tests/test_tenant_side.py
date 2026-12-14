import datetime
import io

import pytest
from django.core.files.uploadedfile import SimpleUploadedFile
from django.urls import reverse
from pypdf import PdfWriter

from tenancies.models import Lease, LeaseDocument
from tenancies.tests.conftest import money

MINE = reverse("my-lease-list")


@pytest.fixture
def renting(landlord, tenant, unit, make_lease, make_user, client_for):
    """The tenant uses the app; returns (their lease, their client)."""
    tenant.user = make_user(landlord=False)
    tenant.save()
    return make_lease(unit, tenant), client_for(tenant.user)


def add_pdf(landlord, lease):
    writer = PdfWriter()
    writer.add_blank_page(width=200, height=200)
    buffer = io.BytesIO()
    writer.write(buffer)
    file = SimpleUploadedFile("lease.pdf", buffer.getvalue(), content_type="application/pdf")
    landlord.client.post(
        reverse("lease-document-list"), {"lease": str(lease.pk), "file": file}, format="multipart"
    )
    return LeaseDocument.objects.get(lease=lease)


@pytest.mark.django_db
def test_a_tenant_sees_their_own_lease_with_its_terms(renting):
    lease, client = renting

    (shown,) = client.get(MINE).json()["results"]

    assert shown["id"] == str(lease.pk)
    assert shown["rent"] == money(150_000)
    assert shown["place"]["unit"] == lease.unit.name
    assert shown["acknowledged"] is False


@pytest.mark.django_db
def test_a_tenant_never_sees_other_leases(
    renting, landlord, make_building, make_unit, make_tenant, make_lease
):
    other_unit = make_unit(make_building(landlord.organisation, name="Other"))
    other = make_lease(other_unit, make_tenant(landlord.organisation, full_name="Eric"))
    _, client = renting

    assert len(client.get(MINE).json()["results"]) == 1
    assert client.get(reverse("my-lease-detail", args=[other.pk])).status_code == 404


@pytest.mark.django_db
def test_confirming_records_when_and_a_change_asks_again(renting, landlord):
    lease, client = renting

    response = client.post(reverse("my-lease-acknowledge", args=[lease.pk]))
    lease.refresh_from_db()
    confirmed = (lease.acknowledged_at, lease.acknowledged_by)
    landlord.client.patch(reverse("lease-detail", args=[lease.pk]), {"due_day": 10}, format="json")
    lease.refresh_from_db()

    assert response.status_code == 200
    assert confirmed[0] is not None
    assert confirmed[1] == lease.tenant.user
    assert lease.acknowledged_at is None


@pytest.mark.django_db
def test_an_ended_lease_is_not_confirmed(renting):
    lease, client = renting
    Lease.objects.filter(pk=lease.pk).update(ended_on=datetime.date(2027, 6, 30))

    response = client.post(reverse("my-lease-acknowledge", args=[lease.pk]))

    assert response.status_code == 400
    assert response.json()["errors"][0]["code"] == "lease_ended"


@pytest.mark.django_db
def test_a_tenant_reads_the_documents_of_their_lease_only(renting, landlord, make_user, client_for):
    lease, client = renting
    document = add_pdf(landlord, lease)
    url = reverse("my-lease-document-file", args=[lease.pk, document.pk])

    stranger = client_for(make_user(landlord=False))

    assert client.get(url).status_code == 200
    assert stranger.get(url).status_code == 404


@pytest.mark.django_db
def test_an_archived_tenant_record_closes_the_tenant_pages(renting, landlord):
    lease, client = renting
    Lease.objects.filter(pk=lease.pk).update(ended_on=datetime.date(2027, 6, 30))
    landlord.client.patch(
        reverse("tenant-detail", args=[lease.tenant_id]), {"archived": True}, format="json"
    )

    assert client.get(MINE).json()["results"] == []
    assert client.get(reverse("my-roles")).json()["roles"] == []
