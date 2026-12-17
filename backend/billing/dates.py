"""Which day it is for billing."""

from datetime import UTC, datetime

from django.utils import timezone

from sync.conflicts import current_edit_ms, to_ms


def now_ms():
    """Now, or when the change sync is applying was made on the phone."""
    return current_edit_ms() or to_ms(timezone.now())


def made_day():
    """The day a person made a record: today, or the day on the phone when sync is
    applying a change made offline. Payments, charges and reversals are dated from it."""
    edit_ms = current_edit_ms()
    if edit_ms is None:
        return timezone.localdate()
    return timezone.localdate(datetime.fromtimestamp(edit_ms / 1000, tz=UTC))


def today():
    """The day the server makes records on its own (rent invoices, credits, late fees)."""
    return timezone.localdate()
