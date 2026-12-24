import time

from django.core.management.base import BaseCommand

from monitoring.jobs import job_run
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
            # Each round is one run: the console sees the loop is alive.
            with job_run("send_notifications") as run:
                count = delivery.send_due()
                run.summary = f"Looked at {count} push notifications."
            if count:
                self.stdout.write(run.summary)
            if not options["loop"]:
                return
            time.sleep(LOOP_SECONDS)
