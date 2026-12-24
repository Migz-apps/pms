from django.core.management.base import BaseCommand
from django.utils import timezone

from monitoring.models import BackupRun


class Command(BaseCommand):
    help = (
        "Record that a database backup finished, for the console's Failures page. Called by "
        "the backup script after each backup, with --failed when it did not succeed."
    )

    def add_arguments(self, parser):
        parser.add_argument("--failed", action="store_true", help="The backup did not succeed.")
        parser.add_argument("--size-bytes", type=int, help="Size of the backup file.")
        parser.add_argument("--note", default="", help="Where it went, or what went wrong.")

    def handle(self, *args, **options):
        BackupRun.objects.create(
            finished_at=timezone.now(),
            succeeded=not options["failed"],
            size_bytes=options["size_bytes"],
            note=options["note"][:200],
        )
        self.stdout.write("Backup recorded.")
