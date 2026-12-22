"""Writing to the ledger: the only way money events enter it.

Call inside the transaction that saves the record causing the money event, so both exist
or neither does. The database checks every rule again when the transaction commits.
"""

from dataclasses import dataclass

from django.db import IntegrityError, transaction

from core.money import Money
from ledger.chart import ACCOUNT_TYPES
from ledger.models import Account, LedgerLine, LedgerTransaction


class LedgerError(ValueError):
    """A posting that breaks the ledger's rules: a mistake in the calling code."""


@dataclass(frozen=True)
class Line:
    """One side of a posting: debits positive, credits negative. A line names its lease
    (which gives its tenant, unit and building), or for money not tied to a lease, such as
    an expense, its building and unit."""

    account: str
    amount: Money
    lease: object = None
    building: object = None
    unit: object = None


def organisation_currency(organisation):
    return organisation.country.currency


def account(organisation, code):
    """The organisation's account with this code, created on first use."""
    if code not in ACCOUNT_TYPES:
        raise LedgerError(f"Unknown account {code!r}.")
    try:
        with transaction.atomic():
            found, _ = Account.objects.get_or_create(
                organisation=organisation, code=code, defaults={"type": ACCOUNT_TYPES[code]}
            )
    except IntegrityError:
        # Created at the same moment by another request.
        found = Account.objects.get(organisation=organisation, code=code)
    return found


def _source(record):
    return record._meta.label_lower, str(record.pk)


def posted_for(record):
    """The transaction posted for `record`, or None."""
    source_type, source_id = _source(record)
    return LedgerTransaction.objects.filter(source_type=source_type, source_id=source_id).first()


def _check(lines, currency):
    if len(lines) < 2:
        raise LedgerError("A transaction needs at least two lines.")
    if any(line.amount.currency != currency for line in lines):
        raise LedgerError(f"Every line must be in {currency}.")
    if any(line.amount.hundredths == 0 for line in lines):
        raise LedgerError("A line cannot be zero.")
    if sum(line.amount.hundredths for line in lines) != 0:
        raise LedgerError("Debits and credits must balance.")


@transaction.atomic
def post(*, organisation, occurred_on, kind, source, lines, created_by=None):
    """Post the money event caused by `source`. Posting the same source again returns the
    transaction already posted: no event is ever counted twice."""
    existing = posted_for(source)
    if existing is not None:
        return existing
    currency = organisation_currency(organisation)
    _check(lines, currency)
    source_type, source_id = _source(source)
    posted = LedgerTransaction.objects.create(
        organisation=organisation,
        occurred_on=occurred_on,
        kind=kind,
        currency=currency,
        source_type=source_type,
        source_id=source_id,
        created_by=created_by,
    )
    LedgerLine.objects.bulk_create(
        _line(posted, account(organisation, line.account), line) for line in lines
    )
    return posted


def _line(posted, to_account, line):
    saved = LedgerLine(
        transaction=posted,
        account=to_account,
        lease=line.lease,
        building=line.building,
        unit=line.unit,
    )
    saved.amount = line.amount
    if line.lease is not None:
        saved.tenant_id = line.lease.tenant_id
        saved.unit_id = line.lease.unit_id
        saved.building_id = line.lease.unit.building_id
    return saved


@transaction.atomic
def reverse(original, *, occurred_on, source, created_by=None):
    """Undo `original` with its exact opposite, dated `occurred_on` (the day of the
    correction, never earlier). A transaction is reversed at most once, and a reversal is
    never reversed: a new money event is recorded instead."""
    existing = posted_for(source)
    if existing is not None:
        return existing
    if original.kind == LedgerTransaction.Kind.REVERSAL:
        raise LedgerError("A reversal cannot be reversed.")
    if LedgerTransaction.objects.filter(reverses=original).exists():
        raise LedgerError("This transaction was already reversed.")
    source_type, source_id = _source(source)
    reversal = LedgerTransaction.objects.create(
        organisation_id=original.organisation_id,
        occurred_on=occurred_on,
        kind=LedgerTransaction.Kind.REVERSAL,
        currency=original.currency,
        source_type=source_type,
        source_id=source_id,
        reverses=original,
        created_by=created_by,
    )
    LedgerLine.objects.bulk_create(
        LedgerLine(
            transaction=reversal,
            account_id=line.account_id,
            amount_hundredths=-line.amount_hundredths,
            amount_currency=line.amount_currency,
            lease_id=line.lease_id,
            tenant_id=line.tenant_id,
            unit_id=line.unit_id,
            building_id=line.building_id,
        )
        for line in original.lines.all()
    )
    return reversal
