from django.core.management.base import BaseCommand
from django.db import transaction

from billing import dates, issuing, late_fees
from tenancies.models import Lease


class Command(BaseCommand):
    help = (
        "Issue the rent invoices now due, give back days after leases that ended early and "
        "add late fees. Run daily (scheduled task in production); running it again the same "
        "day changes nothing."
    )

    def handle(self, *args, **options):
        today = dates.today()
        invoices = fees = 0
        leases = Lease.objects.filter(billing_starts_on__isnull=False).values_list("pk", flat=True)
        for lease_id in leases.iterator():
            invoices += len(issuing.bill_lease(lease_id, today))
            with transaction.atomic():
                lease = Lease.objects.select_for_update().get(pk=lease_id)
                fees += len(late_fees.apply(lease, today))
        self.stdout.write(f"Issued {invoices} rent invoices and credits, and {fees} late fees.")
