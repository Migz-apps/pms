"""The owner statement: what each tenant owed and paid over a period, the income charged, the
money paid out and the net, as a PDF in the reader's language."""

import datetime
import io

import pytest
from pypdf import PdfReader

from reports.figures import lease_rows
from reports.periods import Period
from reports.tests.conftest import JANUARY, STATEMENT


def text_of(response):
    return "\n".join(page.extract_text() for page in PdfReader(io.BytesIO(response.content)).pages)


def hundredths(row):
    return [
        amount.hundredths // 100
        for amount in (
            row.owed_at_start,
            row.charged,
            row.received,
            row.owed_at_end,
            row.deposit_held,
        )
    ]


@pytest.mark.django_db
def test_each_lease_shows_what_was_owed_invoiced_and_paid(landlord, january):
    period = Period(datetime.date(2027, 1, 1), datetime.date(2027, 1, 31))

    (row,) = lease_rows(landlord.organisation, period)

    # Rent 150,000, service charge 20,000 and the opening balance of 40,000 were invoiced.
    assert row.lease_id == str(january.pk)
    assert hundredths(row) == [0, 210_000, 100_000, 110_000, 250_000]


@pytest.mark.django_db
def test_what_was_owed_before_carries_into_the_next_period(landlord, january):
    period = Period(datetime.date(2027, 2, 1), datetime.date(2027, 2, 28))

    (row,) = lease_rows(landlord.organisation, period)

    assert hundredths(row) == [110_000, 0, 0, 110_000, 250_000]


@pytest.mark.django_db
def test_the_statement_pdf_says_what_happened(landlord, january):
    response = landlord.client.get(STATEMENT, JANUARY)

    assert response.status_code == 200
    assert response["Content-Type"] == "application/pdf"
    assert response["Cache-Control"] == "private, no-store"
    assert "statement-20270101-20270131.pdf" in response["Content-Disposition"]
    text = text_of(response)
    for expected in (
        landlord.organisation.name,
        "01/01/2027",
        "All buildings",
        "Aline Uwase",
        "210,000",
        "110,000",
        "Deposits held at the end",
        "250,000",
        "Staff wages",
        "80,000",
        "Net: money received less money paid out",
        "not a tax document",
    ):
        assert expected in text, expected


@pytest.mark.django_db
def test_a_quiet_period_says_so(landlord):
    text = text_of(landlord.client.get(STATEMENT, JANUARY))

    assert "Nothing was owed or paid in this period." in text
    assert "Nothing was paid out in this period." in text


@pytest.mark.django_db
def test_the_statement_is_in_the_readers_language(landlord, january):
    text = text_of(landlord.client.get(STATEMENT, JANUARY, HTTP_ACCEPT_LANGUAGE="fr"))

    assert "Relevé" in text


@pytest.mark.django_db
def test_staff_cannot_get_statements(staff_client):
    assert staff_client.get(STATEMENT, JANUARY).status_code == 403
