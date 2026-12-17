"""Billing records are kept by the database itself: never changed or deleted, each rent
period invoiced once, and every record complete."""

import pytest
from django.db import DatabaseError, IntegrityError, connection, transaction

from billing.models import Receipt, Reversal
from billing.tests.conftest import make_invoice, make_payment, rwf


def refused(change):
    with pytest.raises(DatabaseError, match="append-only"), transaction.atomic():
        change()


def sql_delete(record):
    """Straight to the database, past Django's own checks of protected links."""
    with connection.cursor() as cursor:
        cursor.execute(f"DELETE FROM {record._meta.db_table} WHERE id = %s", [record.pk])  # noqa: S608


@pytest.mark.django_db
def test_invoices_payments_receipts_and_reversals_are_never_changed_or_deleted(lease):
    invoice = make_invoice(lease)
    payment = make_payment(lease)
    receipt = Receipt(organisation=lease.organisation, payment=payment, number="RCT-2027-000001")
    receipt.balance_after = rwf(0)
    receipt.issued_on = payment.paid_on
    receipt.save()
    reversal = Reversal.objects.create(
        organisation=lease.organisation,
        payment=payment,
        reason="Typed twice",
        reversed_on=payment.paid_on,
    )

    for record in (invoice, payment, receipt, reversal):
        refused(
            lambda record=record: type(record).objects.filter(pk=record.pk).update(updated_at=None)
        )
        refused(lambda record=record: sql_delete(record))


@pytest.mark.django_db
def test_a_rent_period_is_invoiced_once(lease):
    make_invoice(lease)

    with pytest.raises(IntegrityError, match="invoice_rent_period_once"), transaction.atomic():
        make_invoice(lease, number="INV-2027-000002")


@pytest.mark.django_db
def test_an_invoice_number_is_used_once_per_organisation(lease):
    make_invoice(lease, kind="other")

    with pytest.raises(IntegrityError, match="invoice_number_once"), transaction.atomic():
        make_invoice(lease, kind="other")


@pytest.mark.django_db
@pytest.mark.parametrize(
    ("fields", "constraint"),
    [
        ({"kind": "rent", "period_start": None, "period_end": None}, "invoice_rent_has_period"),
        ({"kind": "credit"}, "invoice_credit_names_its_invoice"),
        ({"kind": "late_fee"}, "invoice_late_fee_names_its_invoice"),
        ({"kind": "other", "amount": 0}, "invoice_amount_positive"),
    ],
)
def test_incomplete_invoices_are_refused(lease, fields, constraint):
    with pytest.raises(IntegrityError, match=constraint), transaction.atomic():
        make_invoice(lease, **fields)


@pytest.mark.django_db
def test_a_reversal_undoes_exactly_one_record_and_says_why(lease):
    invoice = make_invoice(lease)
    payment = make_payment(lease)

    for fields, constraint in (
        ({"invoice": invoice, "payment": payment}, "reversal_undoes_one_record"),
        ({}, "reversal_undoes_one_record"),
        ({"invoice": invoice, "reason": ""}, "reversal_has_reason"),
    ):
        fields.setdefault("reason", "Wrong amount")
        with pytest.raises(IntegrityError, match=constraint), transaction.atomic():
            Reversal.objects.create(
                organisation=lease.organisation, reversed_on=invoice.issue_date, **fields
            )


@pytest.mark.django_db
def test_the_same_offline_record_is_kept_once(lease):
    make_payment(lease, client_id="phone-1")

    with pytest.raises(IntegrityError, match="payment_recorded_once"), transaction.atomic():
        make_payment(lease, client_id="phone-1")
