"""Balances, summed from the ledger's lines: what tenants owe and the deposits held.

"Owed" is the balance of the account tenants owe (debits); "deposit held" is the balance of
the deposits account (credits), shown as a positive amount.
"""

from django.db.models import Case, F, Sum, When
from django.db.models.functions import Coalesce

from core.money import Money
from ledger.chart import DEPOSITS_HELD, TENANTS_OWE
from ledger.models import LedgerLine

# How balances can be grouped, and the line column for each.
GROUPS = {
    "tenant": "tenant_id",
    "unit": "unit_id",
    "building": "building_id",
    "organisation": "transaction__organisation_id",
}


def _sum_of(code, sign):
    return Coalesce(
        Sum(Case(When(account__code=code, then=F("amount_hundredths") * sign), default=0)), 0
    )


def balances(organisation, by):
    """Rows of {"group", "owed", "deposit_held"} (hundredths) per tenant, unit, building or
    for the organisation as a whole ("group" is its ID), in ID order. Lines without that
    link are left out."""
    column = GROUPS[by]
    return (
        LedgerLine.objects.filter(
            transaction__organisation=organisation,
            account__code__in=(TENANTS_OWE, DEPOSITS_HELD),
            **{f"{column}__isnull": False},
        )
        .values(group=F(column))
        .annotate(owed=_sum_of(TENANTS_OWE, 1), deposit_held=_sum_of(DEPOSITS_HELD, -1))
        .order_by("group")
    )


def deposit_held(lease):
    """What is held as the lease's deposit now."""
    held = LedgerLine.objects.filter(lease=lease, account__code=DEPOSITS_HELD).aggregate(
        total=Coalesce(Sum("amount_hundredths"), 0)
    )["total"]
    # A lease's rent is always in its organisation's currency.
    return Money(-held, lease.rent_currency)
