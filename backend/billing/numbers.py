"""Numbers printed on invoices and receipts: per organisation and year, one after the
other (INV-2027-000001). Labels for people only: records are found by their IDs."""

from django.db import IntegrityError, transaction

from billing.models import DocumentCounter

INVOICE = "INV"
CREDIT = "CRN"
RECEIPT = "RCT"


def _counter(organisation_id, prefix, year):
    try:
        with transaction.atomic():
            DocumentCounter.objects.get_or_create(
                organisation_id=organisation_id, prefix=prefix, year=year
            )
    except IntegrityError:
        pass  # Created at the same moment by another request.
    # Locked until the caller's transaction ends: two records never share a number.
    return DocumentCounter.objects.select_for_update().get(
        organisation_id=organisation_id, prefix=prefix, year=year
    )


def next_number(organisation_id, prefix, on_date):
    """Call inside the transaction that saves the numbered record."""
    counter = _counter(organisation_id, prefix, on_date.year)
    counter.last += 1
    counter.save(update_fields=["last", "updated_at"])
    return f"{prefix}-{on_date.year}-{counter.last:06d}"
