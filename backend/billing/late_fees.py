"""Late fees, as each lease sets them (most set none): once a charge is still unpaid after
its due date and the grace days, one fee is added for it, a fixed amount or a percentage of
what is unpaid then, rounded up to a whole unit. Run every day by `run_billing`; an owner
can waive a fee by reversing it. Fees are not charged on fees, credits or opening
balances."""

import datetime
from fractions import Fraction

from billing import issuing, numbers
from billing.models import Invoice
from billing.position import position_of
from billing.schedule import rounded_up
from tenancies.late_fee_terms import LateFeeKind

# The charges a late fee can be added to.
FEE_BEARING = frozenset({"rent", "service_charge", "utilities", "other"})


def fee_for(lease, unpaid):
    if lease.late_fee_kind == LateFeeKind.FIXED:
        return lease.late_fee_amount
    return rounded_up(
        Fraction(unpaid.hundredths) * Fraction(lease.late_fee_percent) / 100, unpaid.currency
    )


def apply(lease, today, request=None):
    """Adds the fees now due on `lease`; call with the lease locked (see run_billing)."""
    if not lease.late_fee_kind:
        return []
    grace = datetime.timedelta(days=lease.late_fee_grace_days)
    already = set(
        lease.invoices.filter(kind=Invoice.Kind.LATE_FEE).values_list("late_fee_for_id", flat=True)
    )
    fees = []
    for item in position_of(lease).charges:
        charge = item.charge
        late = charge.due_date + grace < today
        if charge.kind not in FEE_BEARING or not late or item.outstanding.hundredths <= 0:
            continue
        if any(str(charged) == charge.id for charged in already):
            continue
        amount = fee_for(lease, item.outstanding)
        if amount.hundredths <= 0:
            continue
        fees.append(
            issuing.issue(
                request,
                lease,
                kind=Invoice.Kind.LATE_FEE,
                amount=amount,
                issue_date=today,
                due_date=today,
                number_prefix=numbers.INVOICE,
                late_fee_for_id=charge.id,
            )
        )
    return fees
