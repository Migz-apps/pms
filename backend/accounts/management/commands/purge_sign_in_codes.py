from django.core.management.base import BaseCommand
from django.utils import timezone

from accounts.codes import DAY
from accounts.models import SignInCode


class Command(BaseCommand):
    help = (
        "Delete one-time codes older than a day (the longest sending limit). "
        "Run daily (scheduled task in production)."
    )

    def handle(self, *args, **options):
        deleted, _ = SignInCode.objects.filter(created_at__lte=timezone.now() - DAY).delete()
        self.stdout.write(f"Deleted {deleted} old one-time codes.")
