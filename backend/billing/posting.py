"""How each billing record is posted to the ledger, in the transaction that saves it."""

from billing.models import Invoice, Reversal
from ledger.chart import INVOICE_INCOME, MONEY_RECEIVED, TENANTS_OWE
from ledger.models import LedgerTransaction
from ledger.posting import Line, post, posted_for, reverse


def _post(record, occurred_on, kind, debit, credit, user):
    return post(
        organisation=record.organisation,
        occurred_on=occurred_on,
        kind=kind,
        source=record,
        lines=[
            Line(debit, record.amount, record.lease),
            Line(credit, -record.amount, record.lease),
        ],
        created_by=user,
    )


def post_invoice(invoice, user=None):
    """A charge: the tenant owes it, as income of its kind. A credit is the opposite of
    the rent it gives days back on."""
    if invoice.kind == Invoice.Kind.CREDIT:
        income = INVOICE_INCOME[invoice.credits.kind]
        kind = LedgerTransaction.Kind.CREDIT
        return _post(invoice, invoice.issue_date, kind, income, TENANTS_OWE, user)
    income = INVOICE_INCOME[invoice.kind]
    kind = LedgerTransaction.Kind.INVOICE
    return _post(invoice, invoice.issue_date, kind, TENANTS_OWE, income, user)


def post_payment(payment, user=None):
    """Money received, so the tenant owes that much less."""
    kind = LedgerTransaction.Kind.PAYMENT
    return _post(payment, payment.paid_on, kind, MONEY_RECEIVED, TENANTS_OWE, user)


def post_reversal(reversal: Reversal, user=None):
    """The exact opposite of what the invoice or payment posted."""
    target = reversal.invoice or reversal.payment
    return reverse(
        posted_for(target), occurred_on=reversal.reversed_on, source=reversal, created_by=user
    )
