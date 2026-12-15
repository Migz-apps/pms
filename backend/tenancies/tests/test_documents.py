import io

import pytest
from django.core.files.storage import default_storage
from django.core.files.uploadedfile import SimpleUploadedFile
from django.urls import reverse
from PIL import Image
from pypdf import PdfWriter
from pypdf.generic import DictionaryObject, NameObject, TextStringObject

from tenancies.models import LeaseDocument

LIST = reverse("lease-document-list")


def pdf(pages=1, password=None, script=None):
    writer = PdfWriter()
    for _ in range(pages):
        writer.add_blank_page(width=200, height=200)
    if script:
        # Runs when the PDF opens, as a crafted file would.
        writer.root_object[NameObject("/OpenAction")] = DictionaryObject(
            {
                NameObject("/S"): NameObject("/JavaScript"),
                NameObject("/JS"): TextStringObject(script),
            }
        )
    if password:
        writer.encrypt(password)
    buffer = io.BytesIO()
    writer.write(buffer)
    return SimpleUploadedFile("my lease.pdf", buffer.getvalue(), content_type="application/pdf")


def photo():
    buffer = io.BytesIO()
    Image.new("RGB", (800, 600), "white").save(buffer, format="JPEG")
    return SimpleUploadedFile("IMG_1.jpg", buffer.getvalue(), content_type="image/jpeg")


@pytest.fixture
def lease(unit, tenant, make_lease):
    return make_lease(unit, tenant)


def upload(client, lease, file, **headers):
    return client.post(LIST, {"lease": str(lease.pk), "file": file}, format="multipart", **headers)


def code(response):
    return response.json()["errors"][0]["code"]


@pytest.mark.django_db
def test_a_pdf_lease_is_stored_as_uploaded(landlord, lease):
    original = pdf(pages=3)
    content = original.read()
    original.seek(0)

    response = upload(landlord.client, lease, original)

    assert response.status_code == 201, response.json()
    document = LeaseDocument.objects.get()
    assert (document.kind, document.pages, document.size_bytes) == ("pdf", 3, len(content))
    with default_storage.open(document.file.name) as stored:
        assert stored.read() == content
    assert "my lease" not in document.file.name


@pytest.mark.django_db
def test_photos_of_a_paper_lease_are_accepted(landlord, lease):
    response = upload(landlord.client, lease, photo())

    assert response.status_code == 201, response.json()
    assert LeaseDocument.objects.get().kind == "photo"


@pytest.mark.django_db
@pytest.mark.parametrize(
    ("file", "expected"),
    [
        (lambda: pdf(password="secret"), "pdf_encrypted"),
        (lambda: pdf(script="app.alert('hi');"), "pdf_active_content"),
        (lambda: pdf(pages=31), "too_many_pages"),
        (
            lambda: SimpleUploadedFile("x.pdf", b"%PDF-1.7 not really a pdf", "application/pdf"),
            "invalid_pdf",
        ),
        (lambda: SimpleUploadedFile("x.txt", b"hello", "text/plain"), "invalid_document"),
    ],
)
def test_unsafe_or_unreadable_files_are_refused(landlord, lease, file, expected):
    response = upload(landlord.client, lease, file())

    assert response.status_code == 400
    assert code(response) == expected
    assert not LeaseDocument.objects.exists()


@pytest.mark.django_db
def test_a_retried_upload_is_stored_once(landlord, lease):
    first = upload(landlord.client, lease, pdf(), HTTP_IDEMPOTENCY_KEY="upload-1")
    again = upload(landlord.client, lease, pdf(), HTTP_IDEMPOTENCY_KEY="upload-1")

    assert (first.status_code, again.status_code) == (201, 201)
    assert LeaseDocument.objects.count() == 1


@pytest.mark.django_db
def test_staff_cannot_see_or_add_documents(staff_client, lease):
    assert staff_client.get(LIST).status_code == 403
    assert upload(staff_client, lease, pdf()).status_code == 403


@pytest.mark.django_db
def test_the_file_is_served_privately_to_managers(landlord, lease):
    upload(landlord.client, lease, pdf())
    document = LeaseDocument.objects.get()

    response = landlord.client.get(reverse("lease-document-file", args=[document.pk]))

    assert response.status_code == 200
    assert response["Content-Type"] == "application/pdf"
    assert response["X-Content-Type-Options"] == "nosniff"
    assert response["Cache-Control"].startswith("private")


@pytest.mark.django_db
def test_deleting_a_document_removes_its_file(landlord, lease, django_capture_on_commit_callbacks):
    upload(landlord.client, lease, pdf())
    document = LeaseDocument.objects.get()

    with django_capture_on_commit_callbacks(execute=True):
        response = landlord.client.delete(reverse("lease-document-detail", args=[document.pk]))

    assert response.status_code == 204
    assert not default_storage.exists(document.file.name)
