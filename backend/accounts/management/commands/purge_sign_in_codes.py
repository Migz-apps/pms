from django.core.management.base import BaseCommand
from django.utils import timezone

from accounts.codes import DAY
from accounts.models import SignInCode
from monitoring.jobs import job_run


class Command(BaseCommand):
    help = (
        "Delete one-time codes older than a day (the longest sending limit). "
        "Run daily (scheduled task in production)."
    )

    def handle(self, *args, **options):
        with job_run("purge_sign_in_codes") as run:
            deleted, _ = SignInCode.objects.filter(created_at__lte=timezone.now() - DAY).delete()
            run.summary = f"Deleted {deleted} old one-time codes."
            self.stdout.write(run.summary)
