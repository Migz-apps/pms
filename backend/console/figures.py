"""The platform's figures for the Overview and Earnings pages, counted from the records."""

from datetime import date, datetime, time

from django.db.models import Count, Sum
from django.db.models.functions import TruncMonth
from django.utils import timezone

from accounts.models import User
from billing.models import Payment
from console import versions
from console.models import DailyStat
from core.money import Money
from organisations.models import LandlordApplication, Organisation
from properties.models import Building, Unit
from tenancies.models import Lease, Tenant

MONTHS = 12
ACTIVE_DAYS = (1, 7, 30)


def current_figures(now=None):
    """What the platform holds now. Platform team accounts are left out of the accounts."""
    now = now or timezone.now()
    return {
        "accounts": User.objects.filter(
            deleted_at__isnull=True, platform_member__isnull=True
        ).count(),
        "landlords": LandlordApplication.objects.filter(status=LandlordApplication.Status.APPROVED)
        .values("user")
        .distinct()
        .count(),
        "organisations": Organisation.objects.filter(closed_at__isnull=True).count(),
        "buildings": Building.objects.filter(archived_at__isnull=True).count(),
        "units": Unit.objects.filter(archived_at__isnull=True).count(),
        "units_let": Lease.objects.filter(ended_on__isnull=True).values("unit").distinct().count(),
        "tenants": Tenant.objects.filter(archived_at__isnull=True).count(),
        **{f"active_{days}d": active_people(days, now) for days in ACTIVE_DAYS},
    }


def active_people(days, now):
    """People who used the app or the console's API in the last `days` days."""
    return versions.used_since(days, now).values("user").distinct().count()


def month_starts(today, count=MONTHS):
    """The first day of each of the last `count` months, oldest first, this month last."""
    year, month = today.year, today.month
    months = []
    for _ in range(count):
        months.append(date(year, month, 1))
        year, month = (year - 1, 12) if month == 1 else (year, month - 1)
    return months[::-1]


def growth(today=None):
    """Per month: new accounts, organisations, buildings and units, and the people active in
    the 30 days before the month's last daily count (empty before counts were kept)."""
    months = month_starts(today or timezone.localdate())
    since = timezone.make_aware(datetime.combine(months[0], time.min))
    new = {
        "sign_ups": _per_month(
            User.objects.filter(platform_member__isnull=True), "created_at", since
        ),
        "organisations": _per_month(Organisation.objects.all(), "created_at", since),
        "buildings": _per_month(Building.objects.all(), "created_at", since),
        "units": _per_month(Unit.objects.all(), "created_at", since),
    }
    active = {}
    for stat in DailyStat.objects.filter(day__gte=months[0]).order_by("day"):
        active[stat.day.replace(day=1)] = stat.active_30d
    return [
        {
            "month": month.isoformat()[:7],
            **{name: counts.get(month, 0) for name, counts in new.items()},
            "active_people": active.get(month),
        }
        for month in months
    ]


def _per_month(queryset, field, since):
    rows = (
        queryset.filter(**{f"{field}__gte": since})
        .annotate(month=TruncMonth(field))
        .values("month")
        .annotate(count=Count("pk"))
    )
    return {timezone.localtime(row["month"]).date(): row["count"] for row in rows}


def earnings(today=None):
    """Rent recorded through the platform per month and currency, by method, less reversed
    payments; how many landlords recorded any. Platform fees and subscriptions start with
    online payments."""
    months = month_starts(today or timezone.localdate())
    payments = Payment.objects.filter(paid_on__gte=months[0], reversal__isnull=True).annotate(
        month=TruncMonth("paid_on")
    )
    totals = {}
    for row in payments.values("month", "amount_currency", "method").annotate(
        total=Sum("amount_hundredths"), count=Count("pk")
    ):
        currency = totals.setdefault(row["month"], {}).setdefault(
            row["amount_currency"], {"total": 0, "count": 0, "by_method": {}}
        )
        currency["total"] += row["total"]
        currency["count"] += row["count"]
        currency["by_method"][row["method"]] = Money(row["total"], row["amount_currency"]).as_api()
    landlords = dict(
        payments.values("month")
        .annotate(count=Count("organisation", distinct=True))
        .values_list("month", "count")
    )
    return {
        "platform_fees": None,
        "subscriptions": None,
        "in_app_payments": payments.filter(channel=Payment.Channel.IN_APP).count(),
        "months": [
            {
                "month": month.isoformat()[:7],
                "landlords_recording": landlords.get(month, 0),
                "currencies": [
                    {
                        "total": Money(figures["total"], code).as_api(),
                        "payments": figures["count"],
                        "by_method": figures["by_method"],
                    }
                    for code, figures in sorted(totals.get(month, {}).items())
                ],
            }
            for month in months
        ],
    }
