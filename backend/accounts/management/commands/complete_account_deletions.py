from django.core.management.base import BaseCommand

from accounts.deletion import complete_deletion, due_for_deletion
from monitoring.jobs import job_run


class Command(BaseCommand):
    help = (
        "Erase accounts whose deletion was asked for more than 30 days ago. "
        "Run daily (scheduled task in production)."
    )

    def handle(self, *args, **options):
        with job_run("complete_account_deletions") as run:
            due = list(due_for_deletion())
            erased = sum(complete_deletion(user) for user in due)
            run.summary = f"Erased {erased} of {len(due)} accounts due for deletion."
            self.stdout.write(run.summary)
