import pytest

from core.money import Money
from ledger import chart
from ledger.balances import deposit_held
from ledger.models import Account, LedgerLine, LedgerTransaction
from ledger.posting import LedgerError, Line, post, posted_for, reverse
from ledger.tests.conftest import DAY, check_as_at_commit, rwf
from tenancies.models import DepositEntry


@pytest.mark.django_db
def test_a_posting_balances_and_keeps_who_and_where(deposit, lease):
    posted = deposit(300_000)
    check_as_at_commit()

    lines = {line.account.code: line for line in posted.lines.select_related("account")}
    assert lines[chart.MONEY_RECEIVED].amount == rwf(300_000)
    assert lines[chart.DEPOSITS_HELD].amount == -rwf(300_000)
    held = lines[chart.DEPOSITS_HELD]
    assert (held.lease, held.tenant_id, held.unit_id) == (lease, lease.tenant_id, lease.unit_id)
    assert held.building_id == lease.unit.building_id
    assert posted.currency == "RWF"
    posted.refresh_from_db()
    assert posted.db_transaction is not None


@pytest.mark.django_db
def test_accounts_are_created_once_per_organisation(deposit):
    deposit(100_000)
    deposit(50_000, kind="refund")

    codes = sorted(Account.objects.values_list("code", flat=True))
    assert codes == sorted([chart.MONEY_RECEIVED, chart.DEPOSITS_HELD])
    assert Account.objects.get(code=chart.DEPOSITS_HELD).type == "liability"


@pytest.mark.django_db
def test_the_same_money_event_is_never_posted_twice(deposit, lease):
    posted = deposit(300_000)
    entry = DepositEntry.objects.get(pk=posted.source_id)

    again = post(
        organisation=lease.organisation,
        occurred_on=DAY,
        kind="deposit_received",
        source=entry,
        lines=[Line(chart.MONEY_RECEIVED, rwf(1), lease), Line(chart.DEPOSITS_HELD, -rwf(1))],
    )

    assert again == posted
    assert LedgerTransaction.objects.count() == 1


@pytest.mark.parametrize(
    ("lines", "message"),
    [
        ([Line(chart.MONEY_RECEIVED, rwf(5))], "two lines"),
        ([Line(chart.MONEY_RECEIVED, rwf(5)), Line(chart.DEPOSITS_HELD, -rwf(4))], "balance"),
        ([Line(chart.MONEY_RECEIVED, rwf(0)), Line(chart.DEPOSITS_HELD, rwf(0))], "zero"),
        (
            [Line(chart.MONEY_RECEIVED, Money(500, "KES")), Line(chart.DEPOSITS_HELD, -rwf(5))],
            "RWF",
        ),
        ([Line("petty_cash", rwf(5)), Line(chart.DEPOSITS_HELD, -rwf(5))], "Unknown account"),
    ],
)
@pytest.mark.django_db
def test_postings_that_break_the_rules_are_refused(lines, message, lease):
    with pytest.raises(LedgerError, match=message):
        post(
            organisation=lease.organisation,
            occurred_on=DAY,
            kind="deposit_received",
            source=lease,
            lines=lines,
        )

    assert not LedgerTransaction.objects.exists()


@pytest.mark.django_db
def test_a_reversal_is_the_exact_opposite_dated_when_it_is_made(deposit, lease):
    original = deposit(300_000)
    later = DAY.replace(day=9)

    reversal = reverse(original, occurred_on=later, source=lease)
    check_as_at_commit()

    assert reversal.reverses == original
    assert reversal.occurred_on == later
    assert reversal.kind == LedgerTransaction.Kind.REVERSAL
    opposite = sorted(-line.amount_hundredths for line in original.lines.all())
    assert sorted(line.amount_hundredths for line in reversal.lines.all()) == opposite
    assert deposit_held(lease) == rwf(0)
    # The original is untouched.
    assert LedgerLine.objects.filter(transaction=original).count() == 2


@pytest.mark.django_db
def test_a_transaction_is_reversed_once_and_a_reversal_never(deposit, lease, unit):
    original = deposit(300_000)
    reversal = reverse(original, occurred_on=DAY, source=lease)

    with pytest.raises(LedgerError, match="already reversed"):
        reverse(original, occurred_on=DAY, source=unit)
    with pytest.raises(LedgerError, match="cannot be reversed"):
        reverse(reversal, occurred_on=DAY, source=unit)


@pytest.mark.django_db
def test_reversing_again_for_the_same_correction_returns_it(deposit, lease):
    original = deposit(300_000)
    first = reverse(original, occurred_on=DAY, source=lease)

    assert reverse(original, occurred_on=DAY, source=lease) == first
    assert posted_for(lease) == first
