import datetime

from django.core.management.base import BaseCommand
from django.utils import timezone

from monitoring.jobs import job_run
from notifications.models import Notification

KEPT_FOR = datetime.timedelta(days=365)


class Command(BaseCommand):
    help = "Delete notifications older than 12 months. Run daily (scheduled task in production)."

    def handle(self, *args, **options):
        with job_run("purge_notifications") as run:
            old = Notification.objects.filter(created_at__lt=timezone.now() - KEPT_FOR)
            deleted, _ = old.delete()
            run.summary = f"Deleted {deleted} old notifications and their deliveries."
            self.stdout.write(run.summary)
