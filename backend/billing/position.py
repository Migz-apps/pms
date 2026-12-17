"""A lease's billing position from the database: what each charge has been paid, the
balance and the arrears (see billing.allocation for the rule)."""

from billing import allocation


def charge_of(invoice):
    return allocation.Charge(
        id=str(invoice.pk),
        kind=invoice.kind,
        due_date=invoice.due_date,
        amount=invoice.amount,
        created_at=invoice.created_at,
        credits=None if invoice.credits_id is None else str(invoice.credits_id),
    )


def position_of(lease):
    """Reversed invoices and payments are left out: they no longer count."""
    invoices = lease.invoices.filter(reversal__isnull=True)
    payments = lease.payments.filter(reversal__isnull=True)
    return allocation.position(
        [charge_of(invoice) for invoice in invoices],
        [payment.amount for payment in payments],
        lease.rent_currency,
    )
