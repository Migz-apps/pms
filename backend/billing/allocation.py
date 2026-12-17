"""What a lease's payments have paid: the charges due first are paid first. Worked out
from the records every time, never stored, so a reversal never leaves stale links. Pure
functions, mirrored on the phone in app/lib/data/models/allocation.dart (change both
together).

Reversed invoices and payments are left out by the caller. A credit lowers the invoice it
gives days back on; money paid beyond every charge is the tenant's credit and pays the
next charge.
"""

import datetime
from dataclasses import dataclass

from core.money import Money

CREDIT = "credit"
# Charges due the same day: rent first, then the others in this order.
KIND_ORDER = ("opening_balance", "rent", "service_charge", "utilities", "other", "late_fee")


@dataclass(frozen=True)
class Charge:
    """One invoice as allocation sees it."""

    id: str
    kind: str
    due_date: datetime.date
    amount: Money
    created_at: datetime.datetime
    # For a credit, the invoice it gives days back on.
    credits: str | None = None


@dataclass(frozen=True)
class Allocated:
    charge: Charge
    due: Money  # The amount less any credit on it.
    paid: Money

    @property
    def outstanding(self):
        return self.due - self.paid


@dataclass(frozen=True)
class Position:
    charges: list  # Of Allocated, in the order they are paid.
    balance: Money  # What the tenant owes; below zero, a credit.

    def arrears(self, today):
        """The unpaid part of charges due before `today`, and the oldest such due date."""
        late = [item for item in self.charges if item.outstanding.hundredths > 0]
        late = [item for item in late if item.charge.due_date < today]
        total = sum((item.outstanding for item in late), Money.zero(self.balance.currency))
        return total, (late[0].charge.due_date if late else None)

    def outstanding_of(self, charge_id):
        for item in self.charges:
            if item.charge.id == charge_id:
                return item.outstanding
        return None


def _order(charge):
    rank = KIND_ORDER.index(charge.kind) if charge.kind in KIND_ORDER else len(KIND_ORDER)
    return (charge.due_date, rank, charge.created_at)


def position(charges, payments, currency):
    """`charges` (Charge, credits included) and `payments` (Money): who paid what."""
    zero = Money.zero(currency)
    credited = {}
    for charge in charges:
        if charge.kind == CREDIT:
            credited[charge.credits] = credited.get(charge.credits, zero) + charge.amount
    left = sum(payments, zero)
    total_due = zero
    allocated = []
    for charge in sorted((c for c in charges if c.kind != CREDIT), key=_order):
        due = max(charge.amount - credited.get(charge.id, zero), zero)
        paid = min(left, due)
        left -= paid
        total_due += due
        allocated.append(Allocated(charge, due, paid))
    return Position(allocated, total_due - sum(payments, zero))
