"""A lease's optional late fee, as the lease says (there is no default): once per late
charge, a fixed amount or a percentage of what is still unpaid, after the grace days.
Applied by billing.late_fees."""

from django.db import models
from django.db.models import Q


class LateFeeKind(models.TextChoices):
    FIXED = "fixed", "Fixed amount"
    PERCENT = "percent", "Percentage of what is unpaid"


# No late fee, or a complete one of either kind.
LATE_FEE_COMPLETE = (
    Q(
        late_fee_kind="",
        late_fee_amount_hundredths__isnull=True,
        late_fee_amount_currency__isnull=True,
        late_fee_percent__isnull=True,
        late_fee_grace_days__isnull=True,
    )
    | Q(
        late_fee_kind=LateFeeKind.FIXED,
        late_fee_amount_hundredths__gt=0,
        late_fee_amount_currency__isnull=False,
        late_fee_percent__isnull=True,
        late_fee_grace_days__isnull=False,
    )
    | Q(
        late_fee_kind=LateFeeKind.PERCENT,
        late_fee_amount_hundredths__isnull=True,
        late_fee_amount_currency__isnull=True,
        late_fee_percent__gt=0,
        late_fee_percent__lte=100,
        late_fee_grace_days__isnull=False,
    )
)
