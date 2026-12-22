"""Photos of repairs: the same checks as property photos, a limit per stage, and files
only for the people who see the repair."""

import pytest
from django.urls import reverse

from maintenance.models import RepairPhoto
from maintenance.photos import MAX_PHOTOS_PER_STAGE
from maintenance.tests.conftest import act
from properties.tests.test_photos import camera_photo, stored

MEMBER_PHOTOS = reverse("repair-photo-list")
TENANT_PHOTOS = reverse("my-repair-photo-list")


def tenant_upload(client, repair):
    body = {"repair": str(repair.pk), "photo": camera_photo()}
    return client.post(TENANT_PHOTOS, body, format="multipart")


def member_upload(client, repair, stage):
    body = {"repair": str(repair.pk), "stage": stage, "photo": camera_photo()}
    return client.post(MEMBER_PHOTOS, body, format="multipart")


@pytest.mark.django_db
def test_a_tenant_adds_photos_of_the_problem_without_their_gps_position(repair, renter, client_for):
    response = tenant_upload(client_for(renter), repair)

    assert response.status_code == 201, response.content
    photo = RepairPhoto.objects.get()
    assert photo.stage == RepairPhoto.Stage.REPORTED
    assert len(stored(photo.image.name).getexif()) == 0


@pytest.mark.django_db
def test_each_stage_takes_a_limited_number_of_photos(landlord, repair):
    responses = [
        member_upload(landlord.client, repair, "done") for _ in range(MAX_PHOTOS_PER_STAGE + 1)
    ]

    assert [response.status_code for response in responses[:-1]] == [201] * MAX_PHOTOS_PER_STAGE
    assert responses[-1].json()["errors"][0]["code"] == "too_many_photos"
    assert member_upload(landlord.client, repair, "reported").status_code == 201


@pytest.mark.django_db
def test_photos_of_the_work_come_from_whoever_fixes_it(landlord, repair, staff, client_for):
    staff_client = client_for(staff, landlord.organisation)
    act(landlord.client, repair, "assigned", assignee=str(staff.pk))

    assert member_upload(staff_client, repair, "done").status_code == 201


@pytest.mark.django_db
def test_files_reach_only_the_people_who_see_the_repair(
    landlord, repair, renter, staff, client_for, make_user
):
    tenant_upload(client_for(renter), repair)
    photo = RepairPhoto.objects.get()

    owner_file = landlord.client.get(reverse("repair-photo-file", args=[photo.pk]))
    tenant_file = client_for(renter).get(reverse("my-repair-photo-file", args=[photo.pk]))
    staff_file = client_for(staff, landlord.organisation).get(
        reverse("repair-photo-file", args=[photo.pk])
    )
    stranger_file = client_for(make_user(landlord=False)).get(
        reverse("my-repair-photo-file", args=[photo.pk])
    )

    assert owner_file.status_code == tenant_file.status_code == 200
    assert staff_file.status_code == stranger_file.status_code == 404


@pytest.mark.django_db
def test_a_finished_repair_keeps_its_photos(landlord, repair, renter, client_for):
    tenant = client_for(renter)
    tenant_upload(tenant, repair)
    act(landlord.client, repair, "cancelled", note="Reported twice.")
    photo = RepairPhoto.objects.get()

    added = tenant_upload(tenant, repair)
    removed = tenant.delete(reverse("my-repair-photo-detail", args=[photo.pk]))

    assert added.status_code == removed.status_code == 400
    assert RepairPhoto.objects.count() == 1


@pytest.mark.django_db
def test_people_remove_only_their_own_photos(landlord, repair, renter, client_for):
    member_upload(landlord.client, repair, "reported")
    photo = RepairPhoto.objects.get()

    response = client_for(renter).delete(reverse("my-repair-photo-detail", args=[photo.pk]))

    assert response.status_code == 403
    assert (
        landlord.client.delete(reverse("repair-photo-detail", args=[photo.pk])).status_code == 204
    )
