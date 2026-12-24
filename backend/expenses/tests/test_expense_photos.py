"""Photos of an expense's receipt: owners and managers only, a limit per expense, never on a
reversal, files only for those who see money, and synced to them."""

import pytest
from django.urls import reverse

from audit.models import AuditEvent
from expenses.models import ExpensePhoto
from expenses.photos import MAX_PHOTOS
from properties.tests.test_photos import camera_photo, stored

PHOTOS = reverse("expense-photo-list")


def upload(client, expense_id):
    return client.post(PHOTOS, {"expense": expense_id, "photo": camera_photo()}, format="multipart")


@pytest.mark.django_db
def test_a_receipt_photo_is_kept_without_its_gps_position(landlord, expense):
    response = upload(landlord.client, expense["id"])

    assert response.status_code == 201, response.content
    photo = ExpensePhoto.objects.get()
    assert len(stored(photo.image.name).getexif()) == 0
    assert AuditEvent.objects.filter(action="expense_photo.added").count() == 1


@pytest.mark.django_db
def test_an_expense_takes_a_limited_number_of_photos(landlord, expense):
    responses = [upload(landlord.client, expense["id"]) for _ in range(MAX_PHOTOS + 1)]

    assert [response.status_code for response in responses[:-1]] == [201] * MAX_PHOTOS
    assert responses[-1].json()["errors"][0]["code"] == "too_many_photos"


@pytest.mark.django_db
def test_a_reversal_takes_no_photo(landlord, expense):
    reversal = landlord.client.post(
        reverse("expense-list"), {"reverses": expense["id"], "reason": "Typed twice"}, format="json"
    ).json()

    response = upload(landlord.client, reversal["id"])

    assert response.json()["errors"][0]["code"] == "photo_of_reversal"


@pytest.mark.django_db
def test_staff_neither_add_nor_see_receipts(landlord, expense, staff, client_for):
    upload(landlord.client, expense["id"])
    photo = ExpensePhoto.objects.get()
    staff_client = client_for(staff, landlord.organisation)

    assert upload(staff_client, expense["id"]).status_code == 403
    assert staff_client.get(reverse("expense-photo-file", args=[photo.pk])).status_code == 403
    assert landlord.client.get(reverse("expense-photo-file", args=[photo.pk])).status_code == 200


@pytest.mark.django_db
def test_a_removed_photo_is_audited(landlord, expense):
    upload(landlord.client, expense["id"])
    photo = ExpensePhoto.objects.get()

    response = landlord.client.delete(reverse("expense-photo-detail", args=[photo.pk]))

    assert response.status_code == 204
    assert not ExpensePhoto.objects.exists()
    assert AuditEvent.objects.filter(action="expense_photo.deleted").count() == 1


@pytest.mark.django_db
def test_owners_receive_receipt_photos_and_staff_do_not(landlord, expense, staff, client_for):
    upload(landlord.client, expense["id"])

    def pulled(user):
        changes = client_for(user).get(reverse("sync-pull"), {"cursor": "0"}).json()["changes"]
        return [row["expense"] for row in changes.get("expense_photos", [])]

    assert pulled(landlord.owner) == [expense["id"]]
    assert pulled(staff) == []
