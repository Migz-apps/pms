"""What people record by hand: one-off charges and payments, each posted to the ledger in
the same transaction, with the lease locked. A payment gets its receipt at once, saying what
the tenant owed after it. Records made offline keep the phone's ID (`client_id`): sent
again, however late, they are found, never recorded twice."""

from django.db import transaction

from billing import dates, events, numbers
from billing.audit import money_event
from billing.models import Invoice, Payment, Receipt
from billing.permissions import require_recorder
from billing.position import position_of
from billing.posting import post_invoice, post_payment
from sync.models import ChangeEvent
from tenancies.models import Lease


def _locked_lease(serializer):
    return Lease.objects.select_for_update().get(pk=serializer.validated_data["lease"].pk)


def already_recorded(model, organisation_id, client_id):
    if client_id is None:
        return None
    return model.objects.filter(organisation_id=organisation_id, client_id=client_id).first()


@transaction.atomic
def add_charge(request, actor, serializer, *, client_id=None):
    """A one-off charge (InvoiceSerializer, kinds in MANUAL_KINDS), issued the day it is
    made."""
    require_recorder(actor)
    lease = _locked_lease(serializer)
    existing = already_recorded(Invoice, lease.organisation_id, client_id)
    if existing is not None:
        return existing
    issued_on = dates.made_day()
    invoice = serializer.save(
        organisation_id=lease.organisation_id,
        number=numbers.next_number(lease.organisation_id, numbers.INVOICE, issued_on),
        issue_date=issued_on,
        client_id=client_id,
        recorded_by=request.user,
    )
    money_event(request, invoice, post_invoice(invoice, request.user))
    events.notify(request, invoice, ChangeEvent.Kind.CREATED, ["kind", "amount", "due_date"])
    return invoice


@transaction.atomic
def record_payment(request, actor, serializer, *, client_id=None):
    """A payment made outside the app (PaymentSerializer), and its receipt."""
    require_recorder(actor)
    lease = _locked_lease(serializer)
    existing = already_recorded(Payment, lease.organisation_id, client_id)
    if existing is not None:
        return existing
    payment = serializer.save(
        organisation_id=lease.organisation_id, client_id=client_id, recorded_by=request.user
    )
    money_event(request, payment, post_payment(payment, request.user))
    issued_on = dates.made_day()
    receipt = Receipt(
        organisation_id=lease.organisation_id,
        payment=payment,
        number=numbers.next_number(lease.organisation_id, numbers.RECEIPT, issued_on),
        issued_on=issued_on,
    )
    receipt.balance_after = position_of(lease).balance
    receipt.save()
    events.notify(request, payment, ChangeEvent.Kind.CREATED, ["amount", "paid_on", "method"])
    events.notify(request, receipt, ChangeEvent.Kind.CREATED, ["number"])
    return payment
