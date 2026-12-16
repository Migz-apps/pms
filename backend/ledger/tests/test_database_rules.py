"""The ledger's rules hold in the database itself, even for code that skips ledger.posting."""

import pytest
from django.db import DatabaseError, IntegrityError, connection, transaction

from ledger import chart
from ledger.models import Account, LedgerLine, LedgerTransaction
from ledger.posting import account, reverse
from ledger.tests.conftest import DAY, check_as_at_commit


def header(organisation, **fields):
    fields.setdefault("kind", "deposit_received")
    fields.setdefault("source_id", "test")
    return LedgerTransaction.objects.create(
        organisation=organisation,
        occurred_on=DAY,
        currency="RWF",
        source_type="tests.source",
        **fields,
    )


def line(posted, code, hundredths, currency="RWF", organisation=None):
    return LedgerLine.objects.create(
        transaction=posted,
        account=account(organisation or posted.organisation, code),
        amount_hundredths=hundredths,
        amount_currency=currency,
    )


def write(organisation, lines, **fields):
    """A transaction with `lines` ([(account code, hundredths)]), then the commit checks;
    undone if anything is refused."""
    with transaction.atomic():
        posted = header(organisation, **fields)
        for code, hundredths in lines:
            line(posted, code, hundredths)
        check_as_at_commit()


@pytest.mark.django_db
@pytest.mark.parametrize(
    ("lines", "match"),
    [
        ([(chart.MONEY_RECEIVED, 500), (chart.DEPOSITS_HELD, -400)], "does not balance"),
        ([(chart.MONEY_RECEIVED, 500)], "at least two lines"),
        ([], "at least two lines"),
    ],
)
def test_incomplete_or_unbalanced_transactions_are_refused_at_commit(lines, match, landlord):
    with pytest.raises(IntegrityError, match=match):
        write(landlord.organisation, lines)

    assert not LedgerTransaction.objects.exists()


@pytest.mark.django_db
def test_a_balanced_transaction_is_accepted(landlord):
    posted = header(landlord.organisation)
    line(posted, chart.MONEY_RECEIVED, 500)
    line(posted, chart.DEPOSITS_HELD, -500)

    check_as_at_commit()


@pytest.mark.django_db
def test_lines_keep_their_transaction_currency_and_organisation(landlord, make_organisation):
    other, _ = make_organisation(name="Other homes")
    posted = header(landlord.organisation)

    with pytest.raises(IntegrityError, match="currency"), transaction.atomic():
        line(posted, chart.MONEY_RECEIVED, 500, currency="KES")
    with pytest.raises(IntegrityError, match="account of its organisation"), transaction.atomic():
        line(posted, chart.MONEY_RECEIVED, 500, organisation=other)
    with pytest.raises(IntegrityError, match="not_zero"), transaction.atomic():
        line(posted, chart.MONEY_RECEIVED, 0)
    # Completed, so the check when the test ends passes.
    line(posted, chart.MONEY_RECEIVED, 500)
    line(posted, chart.DEPOSITS_HELD, -500)


@pytest.mark.django_db
def test_a_money_event_is_posted_once(landlord):
    posted = header(landlord.organisation, source_id="event-1")
    line(posted, chart.MONEY_RECEIVED, 500)
    line(posted, chart.DEPOSITS_HELD, -500)

    with pytest.raises(IntegrityError, match="ledger_source_posted_once"), transaction.atomic():
        header(landlord.organisation, source_id="event-1")


@pytest.mark.django_db
def test_reversals_are_exact_once_only_and_never_reversed(deposit, landlord):
    original = deposit(300_000)

    with pytest.raises(IntegrityError, match="exact opposite"):
        write(
            landlord.organisation,
            [(chart.MONEY_RECEIVED, -100_00), (chart.DEPOSITS_HELD, 100_00)],
            kind="reversal",
            reverses=original,
        )

    reversal = reverse(original, occurred_on=DAY, source=landlord.organisation)
    with pytest.raises(IntegrityError, match="reverses"), transaction.atomic():
        header(landlord.organisation, kind="reversal", reverses=original, source_id="again")
    with pytest.raises(IntegrityError, match="cannot be reversed"), transaction.atomic():
        header(landlord.organisation, kind="reversal", reverses=reversal, source_id="twice")
    with pytest.raises(IntegrityError, match="names_what_it_reverses"), transaction.atomic():
        header(landlord.organisation, kind="reversal", source_id="nothing")


@pytest.mark.django_db
@pytest.mark.parametrize("model", [Account, LedgerTransaction, LedgerLine])
def test_nothing_is_ever_changed_or_deleted(model, deposit):
    deposit(300_000)
    check_as_at_commit()
    row = model.objects.first()
    table = model._meta.db_table

    # Plain SQL, as any code or person with database access could send it.
    for statement in (
        f"UPDATE {table} SET updated_at = now() WHERE id = %s",  # noqa: S608 (model table)
        f"DELETE FROM {table} WHERE id = %s",  # noqa: S608
        f"TRUNCATE {table} CASCADE",
    ):
        with pytest.raises(DatabaseError, match="append-only"), transaction.atomic():
            connection.cursor().execute(statement, [row.pk] if "%s" in statement else None)

    assert model.objects.filter(pk=row.pk).exists()


@pytest.mark.django_db
def test_only_the_test_setting_allows_emptying_the_ledger(deposit):
    deposit(300_000)
    check_as_at_commit()

    with transaction.atomic(), connection.cursor() as cursor:
        cursor.execute("SET LOCAL pms.allow_ledger_truncate = 'on'")
        cursor.execute("TRUNCATE ledger_ledgerline, ledger_ledgertransaction, ledger_account")

        assert not LedgerTransaction.objects.exists()
