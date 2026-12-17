"""The receipt as a PDF: the people allowed to see it, in their language."""

import io

import pytest
from django.urls import reverse
from pypdf import PdfReader

from billing.models import Receipt
from billing.tests.conftest import money


@pytest.fixture
def receipt(landlord, billed_lease):
    landlord.client.post(
        reverse("payment-list"),
        {
            "lease": str(billed_lease.pk),
            "amount": money(200_000),
            "paid_on": "2027-01-06",
            "method": "mobile_money",
            "reference": "MP27010612",
        },
        format="json",
    )
    return Receipt.objects.get()


def text_of(response):
    return PdfReader(io.BytesIO(response.content)).pages[0].extract_text()


@pytest.mark.django_db
def test_the_receipt_pdf_says_what_was_paid(landlord, receipt):
    response = landlord.client.get(reverse("receipt-pdf", args=[receipt.pk]))

    assert response.status_code == 200
    assert response["Content-Type"] == "application/pdf"
    assert response["Cache-Control"] == "private, no-store"
    text = text_of(response)
    for expected in (
        receipt.number,
        "Aline Uwase",
        "RWF 200,000",
        "Mobile money",
        "MP27010612",
        "Credit after this payment",
        "RWF 50,000",
        "not an EBM tax invoice",
    ):
        assert expected in text


@pytest.mark.django_db
def test_the_receipt_pdf_is_in_the_readers_language(landlord, receipt):
    landlord.owner.preferred_language = "rw"
    landlord.owner.save()

    text = text_of(
        landlord.client.get(reverse("receipt-pdf", args=[receipt.pk]), HTTP_ACCEPT_LANGUAGE="fr")
    )

    assert "Reçu" in text


@pytest.mark.django_db
def test_staff_cannot_open_receipts(staff_client, receipt):
    response = staff_client.get(reverse("receipt-pdf", args=[receipt.pk]))

    assert response.status_code == 403
