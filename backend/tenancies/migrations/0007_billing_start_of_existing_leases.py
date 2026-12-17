import datetime

from django.db import migrations
from django.utils import timezone


def _next_due_day(day, due_day):
    candidate = datetime.date(day.year, day.month, due_day)
    if candidate >= day:
        return candidate
    month = day.month % 12 + 1
    return datetime.date(day.year + (day.month == 12), month, due_day)


def billing_start_of_existing_leases(apps, schema_editor):
    """Leases recorded before billing existed are charged from their next due day (or
    their start, if it is still to come), never for periods already past: what tenants
    owed before is entered once as an opening balance. Same rule as billing.schedule,
    written out here so this migration never changes."""
    lease_model = apps.get_model("tenancies", "Lease")
    today = timezone.localdate()
    for lease in lease_model.objects.filter(billing_starts_on__isnull=True):
        if lease.start_date >= today:
            lease.billing_starts_on = lease.start_date
        else:
            lease.billing_starts_on = _next_due_day(today, lease.due_day)
        lease.save(update_fields=["billing_starts_on"])


class Migration(migrations.Migration):
    dependencies = [("tenancies", "0006_lease_late_fees_and_billing_start")]

    # Undoing leaves the dates: the column itself is removed by undoing 0006.
    operations = [
        migrations.RunPython(billing_start_of_existing_leases, migrations.RunPython.noop)
    ]
