from django.core.management.base import BaseCommand
from django.utils import timezone

from console.figures import current_figures
from console.models import DailyStat
from monitoring.jobs import job_run


class Command(BaseCommand):
    help = (
        "Keep today's platform figures (accounts, buildings, people active...) for the "
        "console's growth charts. Run daily, late in the evening (scheduled task in "
        "production); running it again the same day replaces the day's figures."
    )

    def handle(self, *args, **options):
        with job_run("record_daily_stats") as run:
            figures = current_figures()
            DailyStat.objects.update_or_create(day=timezone.localdate(), defaults=figures)
            run.summary = f"{figures['active_30d']} people active in the last 30 days."
            self.stdout.write(run.summary)
