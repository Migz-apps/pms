"""Billing records on phones, for owners and managers (staff receive none). Payments,
one-off charges and reversals can be made offline; they keep the phone's ID so a record
sent again is never made twice. Rent invoices, late fees, credits and receipts are made by
the server and only read. Registered in sync.handlers."""

from billing import recording, reversals
from billing.models import Invoice, Payment, Receipt, Reversal
from billing.permissions import require_recorder
from billing.serializers import (
    InvoiceSerializer,
    PaymentSerializer,
    ReceiptSerializer,
    ReversalSerializer,
)
from organisations.scoping import find_membership
from sync.handler_base import Handler, organisation_id_from
from tenancies.sync_handlers import lease_viewers


class BillingHandler(Handler):
    model = None
    # The service that records a new one: (request, actor, serializer, client_id=).
    service = None
    keeps_client_id = True

    def queryset(self, user, organisation_ids):
        return self.model.objects.filter(organisation_id__in=lease_viewers(user, organisation_ids))

    def snapshot_filter(self, organisation_ids):
        return {"organisation_id__in": organisation_ids}

    def create(self, request, values, organisation_id):
        client_id = values.pop("client_id", None)
        actor = find_membership(request.user, organisation_id_from(organisation_id))
        require_recorder(actor)
        if client_id is not None:
            # Sent again, even long after: the record already made, never a second one.
            existing = recording.already_recorded(self.model, actor.organisation_id, client_id)
            if existing is not None:
                return existing
        serializer = self.serializer_class(
            data=values, context={"request": request, "organisation": actor.organisation}
        )
        serializer.is_valid(raise_exception=True)
        return type(self).service(request, actor, serializer, client_id=client_id)


class InvoiceHandler(BillingHandler):
    entity = "invoices"
    model = Invoice
    serializer_class = InvoiceSerializer
    service = recording.add_charge
    creatable = frozenset({"lease", "kind", "amount", "due_date", "note"})
    references = frozenset({"lease"})


class PaymentHandler(BillingHandler):
    entity = "payments"
    model = Payment
    serializer_class = PaymentSerializer
    service = recording.record_payment
    creatable = frozenset({"lease", "amount", "paid_on", "method", "reference", "note"})
    references = frozenset({"lease"})


class ReceiptHandler(BillingHandler):
    entity = "receipts"
    model = Receipt
    serializer_class = ReceiptSerializer
    keeps_client_id = False

    def queryset(self, user, organisation_ids):
        return super().queryset(user, organisation_ids).select_related("payment")

    def create(self, request, values, organisation_id):
        return Handler.create(self, request, values, organisation_id)


class ReversalHandler(BillingHandler):
    entity = "reversals"
    model = Reversal
    serializer_class = ReversalSerializer
    service = reversals.reverse
    creatable = frozenset({"invoice", "payment", "reason"})
    references = frozenset({"invoice", "payment"})
