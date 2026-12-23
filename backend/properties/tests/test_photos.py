import io

import pytest
from django.core.files.storage import default_storage
from django.core.files.uploadedfile import SimpleUploadedFile
from django.urls import reverse
from PIL import ExifTags, Image

from audit.models import AuditEvent
from organisations.tests.conftest import assign_buildings
from properties import photos
from properties.models import PropertyPhoto

PHOTOS_URL = reverse("property-photo-list")


def camera_photo(size=(2400, 1200), orientation=None, image_format="JPEG", mode="RGB"):
    """A photo as a phone camera saves it, with its GPS position in the metadata."""
    image = Image.new(mode, size, "red")
    exif = Image.Exif()
    gps = exif.get_ifd(ExifTags.IFD.GPSInfo)
    gps[ExifTags.GPS.GPSLatitudeRef] = "S"
    gps[ExifTags.GPS.GPSLatitude] = (1.0, 56.0, 39.0)
    if orientation is not None:
        exif[ExifTags.Base.Orientation] = orientation
    buffer = io.BytesIO()
    image.save(buffer, format=image_format, exif=exif)
    return SimpleUploadedFile("IMG_2041.jpg", buffer.getvalue(), content_type="image/jpeg")


def upload(client, target, file, **headers):
    return client.post(
        PHOTOS_URL, {"building": str(target.pk), "photo": file}, format="multipart", **headers
    )


def stored(name):
    with default_storage.open(name) as file:
        image = Image.open(file)
        image.load()
        return image


@pytest.mark.django_db
def test_a_photo_is_stored_small_and_without_its_gps_position(landlord, make_building):
    building = make_building(landlord.organisation)
    original = camera_photo()
    assert Image.open(original).getexif().get_ifd(ExifTags.IFD.GPSInfo)
    original.seek(0)

    response = upload(landlord.client, building, original)

    assert response.status_code == 201, response.content
    photo = PropertyPhoto.objects.get()
    full, thumbnail = stored(photo.image.name), stored(photo.thumbnail.name)
    assert full.size == (1600, 800) == (photo.width, photo.height)
    assert max(thumbnail.size) == 400
    for image in (full, thumbnail):
        assert len(image.getexif()) == 0
        assert "exif" not in image.info
    assert "IMG_2041" not in photo.image.name
    assert AuditEvent.objects.filter(action="property_photo.added").count() == 1


@pytest.mark.django_db
def test_a_sideways_camera_photo_is_stored_upright(landlord, make_building):
    building = make_building(landlord.organisation)

    upload(landlord.client, building, camera_photo(orientation=6))

    photo = PropertyPhoto.objects.get()
    assert photo.width < photo.height


@pytest.mark.django_db
def test_png_and_webp_photos_are_accepted(landlord, make_building):
    building = make_building(landlord.organisation)

    png = upload(landlord.client, building, camera_photo(image_format="PNG", mode="RGBA"))
    webp = upload(landlord.client, building, camera_photo(image_format="WEBP"))

    assert (png.status_code, webp.status_code) == (201, 201)


@pytest.mark.django_db
@pytest.mark.parametrize(
    "content", [b"not an image at all", b"%PDF-1.7 a document", b"GIF89a\x01\x00\x01\x00"]
)
def test_files_that_are_not_photos_are_refused(landlord, make_building, content):
    building = make_building(landlord.organisation)
    file = SimpleUploadedFile("photo.jpg", content, content_type="image/jpeg")

    response = upload(landlord.client, building, file)

    assert response.status_code == 400
    assert response.json()["errors"][0]["code"] == "invalid_photo"
    assert not PropertyPhoto.objects.exists()


@pytest.mark.django_db
def test_oversized_photos_are_refused(landlord, make_building, monkeypatch):
    building = make_building(landlord.organisation)
    monkeypatch.setattr(photos, "MAX_PIXELS", 1000)
    too_big = SimpleUploadedFile(
        "big.jpg", b"0" * (photos.MAX_UPLOAD_BYTES + 1), content_type="image/jpeg"
    )

    too_many_pixels = upload(landlord.client, building, camera_photo())
    too_many_bytes = upload(landlord.client, building, too_big)

    for response in (too_many_pixels, too_many_bytes):
        assert response.status_code == 400
        assert response.json()["errors"][0]["code"] == "photo_too_large"


@pytest.mark.django_db
def test_a_place_has_a_limited_number_of_photos(landlord, make_building, monkeypatch):
    building = make_building(landlord.organisation)
    monkeypatch.setattr(photos, "MAX_PHOTOS_PER_PLACE", 2)

    responses = [upload(landlord.client, building, camera_photo()) for _ in range(3)]

    assert [response.status_code for response in responses] == [201, 201, 400]
    assert responses[2].json()["errors"][0]["code"] == "too_many_photos"
    assert list(PropertyPhoto.objects.values_list("position", flat=True)) == [0, 1]


@pytest.mark.django_db
def test_a_retried_upload_is_stored_once(landlord, make_building):
    building = make_building(landlord.organisation)
    content = camera_photo().read()

    def send():
        file = SimpleUploadedFile("photo.jpg", content, content_type="image/jpeg")
        return upload(landlord.client, building, file, HTTP_IDEMPOTENCY_KEY="photo-1")

    first, again = send(), send()

    assert first.json() == again.json()
    assert again["Idempotent-Replayed"] == "true"
    assert PropertyPhoto.objects.count() == 1


@pytest.mark.django_db
def test_a_photo_is_for_a_building_or_a_unit(landlord, make_building, make_unit):
    building = make_building(landlord.organisation)
    unit = make_unit(building)

    both = landlord.client.post(
        PHOTOS_URL,
        {"building": str(building.pk), "unit": str(unit.pk), "photo": camera_photo()},
        format="multipart",
    )
    for_unit = landlord.client.post(
        PHOTOS_URL, {"unit": str(unit.pk), "photo": camera_photo()}, format="multipart"
    )

    assert both.json()["errors"][0]["code"] == "photo_target_required"
    assert for_unit.json()["unit"] == str(unit.pk)


@pytest.mark.django_db
def test_photo_files_are_served_to_members_only(
    landlord, staff_client, make_organisation, make_building, client_for
):
    building = make_building(landlord.organisation)
    assign_buildings(staff_client.membership, building)
    photo_id = upload(landlord.client, building, camera_photo()).json()["id"]
    file_url = reverse("property-photo-file", args=[photo_id])
    other, stranger = make_organisation(name="Other")

    for_staff = staff_client.get(file_url, {"size": "thumbnail"})
    for_stranger = client_for(stranger, other).get(file_url)

    assert for_staff.status_code == 200
    assert for_staff["Content-Type"] == "image/jpeg"
    assert max(Image.open(io.BytesIO(b"".join(for_staff.streaming_content))).size) == 400
    assert for_stranger.status_code == 404


@pytest.mark.django_db
def test_staff_cannot_add_photos(landlord, staff_client, make_building):
    building = make_building(landlord.organisation)

    response = upload(staff_client, building, camera_photo())

    assert response.status_code == 403


@pytest.mark.django_db
def test_deleted_photos_leave_no_files_behind(
    landlord, make_building, make_unit, django_capture_on_commit_callbacks
):
    building = make_building(landlord.organisation)
    unit = make_unit(building)
    upload(landlord.client, building, camera_photo())
    landlord.client.post(
        PHOTOS_URL, {"unit": str(unit.pk), "photo": camera_photo()}, format="multipart"
    )
    names = [
        name
        for photo in PropertyPhoto.objects.all()
        for name in (photo.image.name, photo.thumbnail.name)
    ]

    with django_capture_on_commit_callbacks(execute=True):
        response = landlord.client.delete(reverse("building-detail", args=[building.pk]))

    assert response.status_code == 204
    assert not PropertyPhoto.objects.exists()
    assert not any(default_storage.exists(name) for name in names)
