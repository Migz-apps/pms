"""Undoing an invoice or a payment, with the same safeguards as deposits: the whole amount,
once, with the reason, dated the day it is made; owners only, within REVERSAL_WINDOW of the
record being made, then only the platform team from the admin pages. Nothing is hidden:
the reversed record stays, marked as reversed, and everyone involved is told."""

from django.db import transaction
from django.utils.translation import gettext_lazy as _
from rest_framework.exceptions import PermissionDenied, ValidationError

from billing import dates, events
from billing.audit import money_event
from billing.models import Invoice, Reversal
from billing.posting import post_reversal
from billing.recording import already_recorded
from organisations.roles import Permission
from sync.models import ChangeEvent
from tenancies.deposits import OWNERS_ONLY, REVERSAL_WINDOW, made_ms
from tenancies.models import Lease


def _refused(message, code):
    return ValidationError({"reversal": message}, code=code)


def check_reversible(target, by_platform):
    """Once only; a credit before the invoice it gives days back on; owners within the
    window (the platform team at any time)."""
    if Reversal.objects.filter(**{target._meta.model_name: target}).exists():
        raise _refused(_("This was already reversed."), "already_reversed")
    if (
        isinstance(target, Invoice)
        and Invoice.objects.filter(credits=target, reversal__isnull=True).exists()
    ):
        raise _refused(
            _("This invoice has a credit. Reverse the credit first."), "credit_not_reversed"
        )
    too_late = dates.now_ms() - made_ms(target) > REVERSAL_WINDOW.total_seconds() * 1000
    if too_late and not by_platform:
        raise _refused(
            _("Records older than 7 days are reversed by the platform team."),
            "reversal_window_passed",
        )


@transaction.atomic
def reverse(request, actor, serializer, *, client_id=None, by_platform=False):
    """Records the reversal validated by `serializer`. `actor` is the member making it;
    the platform team (`by_platform`) has none."""
    data = serializer.validated_data
    target = data.get("invoice") or data.get("payment")
    Lease.objects.select_for_update().filter(pk=target.lease_id).first()
    existing = already_recorded(Reversal, target.organisation_id, client_id)
    if existing is not None:
        return existing
    if not by_platform and not actor.can(Permission.REVERSE_MONEY):
        raise PermissionDenied(OWNERS_ONLY, code="role_not_allowed")
    check_reversible(target, by_platform)
    reversal = serializer.save(
        organisation_id=target.organisation_id,
        reversed_on=dates.made_day(),
        client_id=client_id,
        recorded_by=request.user,
    )
    money_event(request, reversal, post_reversal(reversal, request.user))
    events.notify(request, reversal, ChangeEvent.Kind.CREATED, ["invoice", "payment", "reason"])
    return reversal
