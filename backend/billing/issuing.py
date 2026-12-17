"""Invoices the server makes on its own: rent, issued ahead of each due date, and credits
for the days after a lease ended early. Run when a lease is saved (just after, in their
own transaction, so a problem here never stops the lease being saved) and every day by
`run_billing`. Running them again changes nothing: a rent period is invoiced once, and an
invoice gets one credit at most."""

import datetime

from django.db import transaction

from billing import dates, events, numbers, schedule
from billing.audit import money_event
from billing.models import Invoice
from billing.posting import post_invoice
from sync.models import ChangeEvent
from tenancies.models import Lease

# A lease change that moves when billing starts, while nothing is invoiced yet.
SCHEDULE_TERMS = frozenset({"start_date", "due_day"})


def billing_start_for(terms):
    """When a new lease's rent is first charged (`terms`: its validated fields)."""
    return schedule.billing_start(terms["start_date"], dates.made_day(), terms["due_day"])


def issue(request, lease, *, kind, amount, issue_date, due_date, number_prefix, **fields):
    """Saves an invoice with its number, posts it, audits it and tells everyone involved.
    Call inside a transaction holding the lease."""
    invoice = Invoice(
        organisation_id=lease.organisation_id,
        lease=lease,
        kind=kind,
        number=numbers.next_number(lease.organisation_id, number_prefix, issue_date),
        issue_date=issue_date,
        due_date=due_date,
        **fields,
    )
    invoice.amount = amount
    invoice.save()
    user = getattr(request, "user", None)
    posted = post_invoice(invoice, user if user is not None and user.is_authenticated else None)
    money_event(request, invoice, posted)
    events.notify(request, invoice, ChangeEvent.Kind.CREATED, ["kind", "amount", "due_date"])
    return invoice


def issue_rent(lease, today, request=None):
    """The rent invoices whose issue day has come: each period's invoice is issued
    ISSUE_LEAD_DAYS before its due date, from the billing start (or the day after the
    last period invoiced) until the lease's last day."""
    if lease.billing_starts_on is None:
        return []
    last = lease.invoices.filter(kind=Invoice.Kind.RENT).order_by("-period_start").first()
    start = lease.billing_starts_on if last is None else last.period_end + schedule.ONE_DAY
    lead = datetime.timedelta(days=schedule.ISSUE_LEAD_DAYS[lease.rent_period_months])
    issued = []
    for period in schedule.periods(
        rent=lease.rent,
        months=lease.rent_period_months,
        due_day=lease.due_day,
        start=start,
        last_day=schedule.last_day_of(lease),
    ):
        if period.due - lead > today:
            break
        issued.append(
            issue(
                request,
                lease,
                kind=Invoice.Kind.RENT,
                amount=period.amount,
                issue_date=today,
                due_date=period.due,
                number_prefix=numbers.INVOICE,
                period_start=period.start,
                period_end=period.end,
            )
        )
    return issued


def credit_unused(lease, today, request=None):
    """Gives back the days after the lease's last day on rent already invoiced for them."""
    last_day = schedule.last_day_of(lease)
    if last_day is None:
        return []
    invoices = lease.invoices.filter(
        kind=Invoice.Kind.RENT,
        period_end__gt=last_day,
        reversal__isnull=True,
        credit__isnull=True,
    )
    credits = []
    for invoice in invoices:
        unused = schedule.unused_part(
            invoice.amount, invoice.period_start, invoice.period_end, last_day
        )
        if unused.hundredths <= 0:
            continue
        credits.append(
            issue(
                request,
                lease,
                kind=Invoice.Kind.CREDIT,
                amount=unused,
                issue_date=today,
                due_date=today,
                number_prefix=numbers.CREDIT,
                period_start=max(last_day + schedule.ONE_DAY, invoice.period_start),
                period_end=invoice.period_end,
                credits=invoice,
            )
        )
    return credits


@transaction.atomic
def bill_lease(lease_id, today, request=None):
    """Rent now due to be issued and credits now due, for one lease, with it locked."""
    lease = Lease.objects.select_for_update().select_related("unit").get(pk=lease_id)
    return issue_rent(lease, today, request) + credit_unused(lease, today, request)


def lease_saved(request, lease, changed=frozenset()):
    """Call inside the transaction saving `lease`. Moves the billing start when the
    lease's start or due day changed before anything was invoiced, then bills the lease
    once the save is committed."""
    if SCHEDULE_TERMS & set(changed) and not lease.invoices.filter(kind="rent").exists():
        lease.billing_starts_on = schedule.billing_start(
            lease.start_date, dates.made_day(), lease.due_day
        )
        lease.save(update_fields=["billing_starts_on", "updated_at"])
    lease_id = lease.pk
    transaction.on_commit(lambda: bill_lease(lease_id, dates.today(), request), robust=True)
