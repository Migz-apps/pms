"""Reminders made by the daily send_reminders run (09:00 Kigali time in production).

For the tenant, one message per lease covering every charge concerned, never once it is
paid: on the due date, then while something is late every 3 days for the first 30 days and
weekly after that. From then on each weekly reminder also tells the owners and managers.
They are also told once when the tenant becomes late, and when a lease's end or notice
deadline comes near. A day the run was missed is caught up the next day; running it twice
sends nothing twice (each reminder carries a key for its day).
"""

import datetime

from billing.position import position_of
from notifications import lease_reminders
from notifications.kinds import Kind
from notifications.models import Notification
from notifications.services import notify
from notifications.values import about_lease

LATE_EVERY_DAYS = 3
WEEKLY_AFTER_DAYS = 30
WEEKLY_EVERY_DAYS = 7


def late_interval(days_late):
    return LATE_EVERY_DAYS if days_late <= WEEKLY_AFTER_DAYS else WEEKLY_EVERY_DAYS


def remind(lease, today, managers):
    """Every reminder due on `today` for `lease`; returns how many notifications were made."""
    made = _lease_dates(lease, today, managers)
    if lease.billing_starts_on is None:
        return made
    position = position_of(lease)
    return made + _due_today(lease, today, position) + _late(lease, today, position, managers)


def _send(lease, kind, people, values, key, audience):
    return len(
        notify(
            people,
            kind,
            {**about_lease(lease), **values, "audience": audience},
            organisation_id=lease.organisation_id,
            target=("leases", lease.pk),
            key=key,
        )
    )


def _due_today(lease, today, position):
    tenant_user = lease.tenant.user_id
    due = [
        item.outstanding
        for item in position.charges
        if item.charge.due_date == today and item.outstanding.hundredths > 0
    ]
    if tenant_user is None or not due:
        return 0
    values = {"amount": sum(due[1:], due[0]).as_api(), "due_date": today}
    key = f"rent_due:{lease.pk}:{today}"
    return _send(lease, Kind.RENT_DUE, [tenant_user], values, key, "tenant")


def _late(lease, today, position, managers):
    total, since = position.arrears(today)
    if since is None:
        return 0
    values = {"amount": total.as_api(), "since": since}
    # Owners and managers hear once when the tenant becomes late.
    made = _send(
        lease, Kind.TENANT_LATE, managers, values, f"tenant_late:{lease.pk}:{since}", "manager"
    )
    days_late = (today - since).days
    tenant_user = lease.tenant.user_id
    if tenant_user is None or not _tenant_reminder_due(lease, tenant_user, since, days_late, today):
        return made
    late = {**values, "reminded_on": today}
    sent = _send(
        lease, Kind.RENT_LATE, [tenant_user], late, f"rent_late:{lease.pk}:{today}", "tenant"
    )
    if sent and days_late > WEEKLY_AFTER_DAYS:
        made += _send(
            lease,
            Kind.TENANT_REMINDED,
            managers,
            late,
            f"tenant_reminded:{lease.pk}:{today}",
            "manager",
        )
    return made + sent


def _tenant_reminder_due(lease, tenant_user, since, days_late, today):
    if days_late < LATE_EVERY_DAYS:
        return False
    sent_on = [
        datetime.date.fromisoformat(values["reminded_on"])
        for values in Notification.objects.filter(
            recipient_id=tenant_user, kind=Kind.RENT_LATE, target_id=str(lease.pk)
        ).values_list("values", flat=True)
    ]
    # A reminder from before this late spell started does not count.
    last_day = max((day for day in sent_on if day >= since), default=None)
    if last_day is None:
        return True
    return (today - last_day).days >= late_interval(days_late)


def _lease_dates(lease, today, managers):
    made = 0
    for kind, date in lease_reminders.lease_reminders(lease, today):
        made += _send(
            lease,
            Kind.LEASE_REMINDER,
            managers,
            {"reminder": kind, "date": date},
            f"{kind}:{lease.pk}:{date}",
            "manager",
        )
    return made
