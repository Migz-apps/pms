from django.core.management.base import BaseCommand
from django.utils import timezone

from core.api.idempotency import KEY_LIFETIME
from core.models import IdempotencyRecord
from sync.models import RefusedChange


class Command(BaseCommand):
    help = (
        "Delete expired idempotency keys (sync change IDs among them) and the values of "
        "refused offline changes kept as long. Run daily (scheduled task in production)."
    )

    def handle(self, *args, **options):
        now = timezone.now()
        deleted, _ = IdempotencyRecord.objects.filter(expires_at__lte=now).delete()
        refused, _ = RefusedChange.objects.filter(created_at__lte=now - KEY_LIFETIME).delete()
        self.stdout.write(
            f"Deleted {deleted} expired idempotency keys and {refused} refused change values."
        )
