from django.core.management.base import BaseCommand
from django.db import transaction
from django.db.models import Q

from billing import dates
from monitoring.jobs import job_run
from notifications import reminders, task_rules
from organisations.services import managers_of
from tenancies.models import Lease


class Command(BaseCommand):
    help = (
        "Send the rent, lease and task reminders due today. Run daily at 09:00 (scheduled task in "
        "production); running it again the same day sends nothing twice."
    )

    def handle(self, *args, **options):
        with job_run("send_reminders") as run:
            today = dates.today()
            leases = Lease.objects.filter(
                Q(billing_starts_on__isnull=False)
                | Q(ended_on__isnull=True, end_date__isnull=False)
            ).select_related("tenant", "unit__building", "organisation")
            managers = {}
            made = 0
            for lease in leases.iterator(chunk_size=200):
                if lease.organisation_id not in managers:
                    managers[lease.organisation_id] = managers_of(lease.organisation_id)
                with transaction.atomic():
                    made += reminders.remind(lease, today, managers[lease.organisation_id])
            with transaction.atomic():
                made += task_rules.remind(today)
            run.summary = f"Made {made} reminders."
            self.stdout.write(run.summary)
