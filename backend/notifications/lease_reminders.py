"""When owners and managers are reminded of a lease's end and its notice deadline: the same
rule as the app's "Needs attention" list, mirrored from app/lib/data/models/lease_reminders.dart
(change both together)."""

import datetime

# Days before the date, by how often rent is paid: the shorter the cycle, the shorter the
# warning.
REMINDER_LEAD_DAYS = {1: 15, 3: 30, 6: 45, 12: 60}

ENDING, NOTICE_DEADLINE = "ending", "notice_deadline"


def lease_reminders(lease, today):
    """[(kind, date)] showing on `today` for an open lease with an end date."""
    if lease.ended_on is not None or lease.end_date is None:
        return []
    lead = REMINDER_LEAD_DAYS[lease.rent_period_months]
    reminders = []
    if (lease.end_date - today).days <= lead:
        reminders.append((ENDING, lease.end_date))
    if lease.notice_days:
        deadline = lease.end_date - datetime.timedelta(days=lease.notice_days)
        # A passed deadline is no longer a reminder: the end itself is.
        if 0 <= (deadline - today).days <= lead:
            reminders.append((NOTICE_DEADLINE, deadline))
    return reminders
