import time

from django.core.management.base import BaseCommand

from notifications import delivery

LOOP_SECONDS = 60


class Command(BaseCommand):
    help = (
        "Send the push notifications now due, and retry failed ones. Run every minute "
        "(scheduled task in production); --loop keeps it running (development)."
    )

    def add_arguments(self, parser):
        parser.add_argument(
            "--loop", action="store_true", help=f"Run again every {LOOP_SECONDS} seconds."
        )

    def handle(self, *args, **options):
        while True:
            count = delivery.send_due()
            if count:
                self.stdout.write(f"Looked at {count} push notifications.")
            if not options["loop"]:
                return
            time.sleep(LOOP_SECONDS)
