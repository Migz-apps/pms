"""Who hears about billing records: the organisation's owners and managers and the lease's
tenant when they have an account (for a payment: the payer and the receivers)."""

from billing.models import Invoice, Payment, Receipt, Reversal
from organisations.services import managers_of
from sync.events import record_change

# Sync entity names, as phones know them.
ENTITIES = {
    Invoice: "invoices",
    Payment: "payments",
    Receipt: "receipts",
    Reversal: "reversals",
}


def lease_of(record):
    if isinstance(record, Receipt):
        return record.payment.lease
    if isinstance(record, Reversal):
        return (record.invoice or record.payment).lease
    return record.lease


def involved(record):
    recipients = managers_of(record.organisation_id)
    tenant_user = lease_of(record).tenant.user_id
    if tenant_user is not None:
        recipients.append(tenant_user)
    return recipients


def notify(request, record, kind, fields):
    record_change(
        request,
        ENTITIES[type(record)],
        record.pk,
        kind,
        organisation_id=record.organisation_id,
        fields=fields,
        recipient_ids=involved(record),
        record=record,
    )
