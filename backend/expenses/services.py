"""Recording money paid out and undoing it, shared by the API, offline sync and the admin
pages, so all apply the same rules, ledger postings, audit log and change events. Expenses
made offline keep the phone's ID (`client_id`): sent again, however late, they are found,
never recorded twice."""

from django.db import transaction
from django.utils.translation import gettext_lazy as _
from rest_framework.exceptions import PermissionDenied, ValidationError

from billing import dates
from billing.permissions import require_recorder
from billing.recording import already_recorded
from expenses.audit import money_event
from expenses.models import Expense
from expenses.posting import post_expense, post_reversal
from organisations.roles import Permission
from organisations.services import managers_of
from sync.events import record_change
from sync.models import ChangeEvent
from tenancies.deposits import OWNERS_ONLY, REVERSAL_WINDOW, made_ms


@transaction.atomic
def record(request, actor, serializer, *, client_id=None):
    """A cost paid out (ExpenseSerializer): owners and managers, also offline."""
    require_recorder(actor)
    existing = already_recorded(Expense, actor.organisation_id, client_id)
    if existing is not None:
        return existing
    repair = serializer.validated_data["repair"]
    expense = serializer.save(
        organisation=actor.organisation,
        building_id=repair.building_id,
        unit_id=repair.unit_id,
        client_id=client_id,
        recorded_by=request.user,
    )
    money_event(request, expense, post_expense(expense, request.user))
    notify(request, expense)
    return expense


def _refused(message, code):
    return ValidationError({"reversal": message}, code=code)


def check_reversible(target, by_platform):
    """Once only, never a reversal itself; owners within the window (the platform team at
    any time)."""
    if target.reverses_id is not None:
        raise _refused(
            _("A reversal cannot be reversed. Record a new entry instead."), "reversal_of_reversal"
        )
    if Expense.objects.filter(reverses=target).exists():
        raise _refused(_("This was already reversed."), "already_reversed")
    too_late = dates.now_ms() - made_ms(target) > REVERSAL_WINDOW.total_seconds() * 1000
    if too_late and not by_platform:
        raise _refused(
            _("Records older than 7 days are reversed by the platform team."),
            "reversal_window_passed",
        )


@transaction.atomic
def reverse(request, actor, serializer, *, client_id=None, by_platform=False):
    """Undoes the expense named by `serializer` (ExpenseReversalSerializer), dated the day it
    is made. `actor` is the member making it; the platform team (`by_platform`) has none."""
    target = Expense.objects.select_for_update().get(pk=serializer.validated_data["reverses"].pk)
    existing = already_recorded(Expense, target.organisation_id, client_id)
    if existing is not None:
        return existing
    if not by_platform and not actor.can(Permission.REVERSE_MONEY):
        raise PermissionDenied(OWNERS_ONLY, code="role_not_allowed")
    check_reversible(target, by_platform)
    reversal = Expense(
        organisation_id=target.organisation_id,
        building_id=target.building_id,
        unit_id=target.unit_id,
        repair_id=target.repair_id,
        category=target.category,
        paid_on=dates.made_day(),
        method=target.method,
        paid_to=target.paid_to,
        reverses=target,
        reason=serializer.validated_data["reason"],
        client_id=client_id,
        recorded_by=request.user,
    )
    reversal.amount = target.amount
    reversal.save()
    money_event(request, reversal, post_reversal(reversal, request.user))
    notify(request, reversal)
    return reversal


def notify(request, expense):
    """Owners and managers hear about money paid out; tenants and staff never do."""
    record_change(
        request,
        "expenses",
        expense.pk,
        ChangeEvent.Kind.CREATED,
        organisation_id=expense.organisation_id,
        fields=["amount", "paid_on", "method", "reverses"],
        recipient_ids=managers_of(expense.organisation_id),
        record=expense,
    )
