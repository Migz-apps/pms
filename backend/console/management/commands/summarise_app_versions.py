from django.core.management.base import BaseCommand

from console import versions
from monitoring.jobs import job_run


class Command(BaseCommand):
    help = (
        "Count the phone app versions in use this week (devices used in the last 30 days), "
        "for the console's App versions page. Run weekly, on Monday mornings (scheduled task "
        "in production); running it again the same week replaces the week's count."
    )

    def handle(self, *args, **options):
        with job_run("summarise_app_versions") as run:
            rows = versions.summarise()
            run.summary = f"Counted {rows} app versions in use."
            self.stdout.write(run.summary)
