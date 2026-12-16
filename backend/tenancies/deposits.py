"""Deposit money: recording entries and undoing them, always together with the ledger.

Each entry is posted to the ledger in the same transaction, with the lease locked so two
entries at the same moment cannot both spend the same deposit. A mistake is undone by a
reversal: a new entry, for the whole amount, with a reason, dated the day it is made. Only
owners reverse, within REVERSAL_WINDOW of the entry being made; after that only the
platform team can, from the admin pages. Every entry and reversal is in the audit log and
tells everyone involved, the tenant included.
"""

from datetime import UTC, datetime, timedelta

from django.db import transaction
from django.utils import timezone
from django.utils.translation import gettext_lazy as _
from rest_framework.exceptions import PermissionDenied, ValidationError

from core.money import Money
from ledger.balances import deposit_held
from ledger.chart import DEPOSIT_POSTINGS
from ledger.posting import Line, post, posted_for, reverse
from organisations.roles import Permission
from sync.conflicts import current_edit_ms, to_ms
from sync.models import ChangeEvent
from tenancies import audit, services
from tenancies.models import DepositEntry, Lease

REVERSAL_WINDOW = timedelta(days=7)
OWNERS_ONLY = _("Only owners can reverse money records.")


def effect(kind, amount, reverses=None):
    """How an entry changes the deposit held."""
    if kind == DepositEntry.Kind.REVERSAL:
        return -effect(reverses.kind, reverses.amount)
    return amount if kind == DepositEntry.Kind.RECEIVED else -amount


def check_held(lease, kind, amount, reverses=None):
    """Money paid out, or a receipt undone, never exceeds what is held."""
    if deposit_held(lease) + effect(kind, amount, reverses) < Money.zero(amount.currency):
        raise ValidationError(
            {"amount": _("This is more than the deposit held.")}, code="more_than_held"
        )


def made_ms(entry):
    """When the entry was made (ms): on the phone for an entry made offline (sync dates it
    from then), otherwise when the server saved it. The reversal window counts from it."""
    return min(entry.field_changed_at.values(), default=None) or to_ms(entry.created_at)


def _now_ms():
    """Now, or when the change sync is applying was made on the phone."""
    return current_edit_ms() or to_ms(timezone.now())


def check_reversible(entry):
    """An entry is reversed once, and a reversal never: a new entry is recorded instead."""
    if entry.kind == DepositEntry.Kind.REVERSAL:
        raise ValidationError(
            {"reverses": _("A reversal cannot be reversed. Record a new entry instead.")},
            code="not_reversible",
        )
    if DepositEntry.objects.filter(reverses=entry).exists():
        raise ValidationError(
            {"reverses": _("This entry was already reversed.")}, code="already_reversed"
        )


def _check_reversal(actor, reversed_entry, by_platform):
    if not by_platform and not actor.can(Permission.REVERSE_MONEY):
        raise PermissionDenied(OWNERS_ONLY, code="role_not_allowed")
    # Again with the lease locked: two reversals sent at the same moment.
    check_reversible(reversed_entry)
    too_late = _now_ms() - made_ms(reversed_entry) > REVERSAL_WINDOW.total_seconds() * 1000
    if too_late and not by_platform:
        raise ValidationError(
            {"reverses": _("Entries older than 7 days are reversed by the platform team.")},
            code="reversal_window_passed",
        )


def _today():
    return timezone.localdate(datetime.fromtimestamp(_now_ms() / 1000, tz=UTC))


@transaction.atomic
def record(request, actor, serializer, *, client_id=None, by_platform=False):
    """Save a deposit entry (or a reversal) validated by `serializer`, post it to the
    ledger, audit it and tell everyone involved. `actor` is the member recording it; the
    platform team (`by_platform`) has none."""
    if not by_platform:
        services.require_tenant_manager(actor)
    data = serializer.validated_data
    lease = Lease.objects.select_for_update().get(pk=data["lease"].pk)
    if client_id is not None:
        existing = DepositEntry.objects.filter(
            organisation_id=lease.organisation_id, client_id=client_id
        ).first()
        if existing is not None:
            return existing
    reversed_entry = data.get("reverses")
    extra = {}
    if reversed_entry is not None:
        _check_reversal(actor, reversed_entry, by_platform)
        extra["entry_date"] = _today()
    check_held(lease, data["kind"], data["amount"], reversed_entry)
    entry = serializer.save(
        organisation_id=lease.organisation_id,
        client_id=client_id,
        recorded_by=request.user,
        **extra,
    )
    posted = _post(entry, request.user)
    audit.deposit(request, entry, posted)
    services.notify(request, entry, ChangeEvent.Kind.CREATED, audit.snapshot(entry))
    return entry


def _post(entry, user):
    if entry.kind == DepositEntry.Kind.REVERSAL:
        return reverse(
            posted_for(entry.reverses), occurred_on=entry.entry_date, source=entry, created_by=user
        )
    kind, debit, credit = DEPOSIT_POSTINGS[entry.kind]
    return post(
        organisation=entry.organisation,
        occurred_on=entry.entry_date,
        kind=kind,
        source=entry,
        lines=[Line(debit, entry.amount, entry.lease), Line(credit, -entry.amount, entry.lease)],
        created_by=user,
    )
