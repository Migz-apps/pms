from django.core.management.base import BaseCommand

from accounts.deletion import complete_deletion, due_for_deletion


class Command(BaseCommand):
    help = (
        "Erase accounts whose deletion was asked for more than 30 days ago. "
        "Run daily (scheduled task in production)."
    )

    def handle(self, *args, **options):
        due = list(due_for_deletion())
        erased = sum(complete_deletion(user) for user in due)
        self.stdout.write(f"Erased {erased} of {len(due)} accounts due for deletion.")
