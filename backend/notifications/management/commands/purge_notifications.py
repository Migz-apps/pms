import datetime

from django.core.management.base import BaseCommand
from django.utils import timezone

from notifications.models import Notification

KEPT_FOR = datetime.timedelta(days=365)


class Command(BaseCommand):
    help = "Delete notifications older than 12 months. Run daily (scheduled task in production)."

    def handle(self, *args, **options):
        deleted, _ = Notification.objects.filter(created_at__lt=timezone.now() - KEPT_FOR).delete()
        self.stdout.write(f"Deleted {deleted} old notifications and their deliveries.")
