"""When rent is charged: a lease's rent periods, their due dates and amounts. Pure
functions of the lease's terms, mirrored on the phone in
app/lib/data/models/rent_schedule.dart (change both together).

Rent is paid in advance: a period starts on its due date and lasts until the day before
the next one, every `rent_period_months` months on the lease's due day. A lease starting
between due days first pays for the days until the first due day; one ending mid-period
pays for the days it lasts. Partial periods are worked out by day, rounded up to a whole
unit (francs are not split in practice), like every amount billing works out.
"""

import datetime
import math
from dataclasses import dataclass
from fractions import Fraction

from core.money import HUNDREDTHS_PER_UNIT, Money

ONE_DAY = datetime.timedelta(days=1)

# How many days before its due date a rent invoice is issued, by rent period in months:
# the same lead as the lease reminders in the app.
ISSUE_LEAD_DAYS = {1: 15, 3: 30, 6: 45, 12: 60}


@dataclass(frozen=True)
class Period:
    start: datetime.date
    end: datetime.date  # The last day covered.
    amount: Money

    @property
    def due(self):
        return self.start


def add_months(day, months, due_day):
    """The due day `months` months after (or before) the month of `day`."""
    index = day.year * 12 + day.month - 1 + months
    return datetime.date(index // 12, index % 12 + 1, due_day)


def first_due_on_or_after(day, due_day):
    candidate = datetime.date(day.year, day.month, due_day)
    return candidate if candidate >= day else add_months(candidate, 1, due_day)


def billing_start(start_date, recorded_on, due_day):
    """The first day rent is charged: the start of a new lease; for a lease already
    running when it was recorded, its next due day (what was owed before that is entered
    once as an opening balance)."""
    if start_date >= recorded_on:
        return start_date
    return first_due_on_or_after(recorded_on, due_day)


def rounded_up(hundredths, currency):
    """An exact amount in hundredths (int, Fraction or Decimal), rounded up to a whole unit."""
    units = math.ceil(Fraction(hundredths) / HUNDREDTHS_PER_UNIT)
    return Money(units * HUNDREDTHS_PER_UNIT, currency)


def prorated(amount, days, of_days):
    """`days` days' worth of an amount charged for `of_days` days, rounded up."""
    return rounded_up(Fraction(amount.hundredths * days, of_days), amount.currency)


def _period(start, end, full_days, rent, last_day):
    if last_day is not None and last_day < end:
        end = last_day
    days = (end - start).days + 1
    amount = rent if days == full_days else prorated(rent, days, full_days)
    return Period(start, end, amount)


def periods(*, rent, months, due_day, start, last_day=None):
    """The rent periods from `start` (the first day not invoiced yet) on, until
    `last_day` (the lease's last day) or without end. A generator: take what you need."""
    if last_day is not None and last_day < start:
        return
    due = first_due_on_or_after(start, due_day)
    if start < due:
        full_days = (due - add_months(due, -months, due_day)).days
        yield _period(start, due - ONE_DAY, full_days, rent, last_day)
    while last_day is None or due <= last_day:
        next_due = add_months(due, months, due_day)
        yield _period(due, next_due - ONE_DAY, (next_due - due).days, rent, last_day)
        due = next_due


def last_day_of(lease):
    """The lease's last day: when it actually ended, otherwise its planned end, if any."""
    return lease.ended_on or lease.end_date


def unused_part(amount, start, end, last_day):
    """What a charge of `amount` for the days `start`..`end` gives back when the lease's
    last day is `last_day`: the days after it, worked out by day. Zero if none."""
    if last_day >= end:
        return Money.zero(amount.currency)
    used_days = max((last_day - start).days + 1, 0)
    return amount - prorated(amount, used_days, (end - start).days + 1)
