"""Support search: people, buildings, payments and charges from one search box. People are
found by part of their name or by their full phone number or email (contacts are encrypted,
so only a full one finds anyone); receipts and charges by their number."""

from django.db.models import Q

from accounts.contacts import exact_contact
from accounts.models import User
from billing.models import Invoice, Payment
from console.serializers import contact_of
from properties.models import Building

RESULTS = 20
SHORTEST_TERM = 2
# Seven digits or more: a phone number rather than a name.
PHONE_DIGITS = 7


def looks_like_contact(term):
    return "@" in term or sum(character.isdigit() for character in term) >= PHONE_DIGITS


def search(term):
    matches = Q(full_name__icontains=term)
    if looks_like_contact(term):
        matches |= exact_contact(term)
    people = (
        User.objects.filter(matches)
        .select_related("platform_member")
        .order_by("full_name", "pk")[:RESULTS]
    )
    buildings = (
        Building.objects.filter(Q(name__icontains=term) | Q(address__icontains=term))
        .select_related("organisation")
        .order_by("name", "pk")[:RESULTS]
    )
    payments = (
        money_records(Payment)
        .filter(Q(receipt__number__iexact=term) | Q(reference__iexact=term))
        .select_related("receipt")[:RESULTS]
    )
    invoices = money_records(Invoice).filter(number__iexact=term)[:RESULTS]
    return {
        "people": [person_summary(user) for user in people],
        "buildings": [building_summary(building) for building in buildings],
        "payments": [payment_summary(payment) for payment in payments],
        "charges": [charge_summary(invoice) for invoice in invoices],
    }


def money_records(model):
    """Payments or charges with what their pages show, newest first."""
    return model.objects.select_related(
        "lease__tenant", "lease__unit__building", "organisation", "reversal"
    ).order_by("-created_at")


def person_summary(user):
    return {
        "id": str(user.pk),
        "full_name": user.full_name,
        "contact": contact_of(user),
        "created_at": user.created_at,
        "is_active": user.is_active,
        "deleted": user.deleted_at is not None,
        "platform_team": hasattr(user, "platform_member"),
    }


def organisation_of(record):
    organisation = record.organisation
    return {"id": str(organisation.pk), "name": organisation.name}


def building_summary(building):
    return {
        "id": str(building.pk),
        "name": building.name,
        "address": building.address,
        "organisation": organisation_of(building),
        "archived": building.archived_at is not None,
    }


def lease_summary(lease):
    unit = lease.unit
    return {
        "id": str(lease.pk),
        "tenant": lease.tenant.full_name,
        "place": f"{unit.building.name} · {unit.name}",
        "start_date": lease.start_date,
        "ended_on": lease.ended_on,
    }


def reversal_of(record):
    reversal = getattr(record, "reversal", None)
    if reversal is None:
        return None
    return {"reason": reversal.reason, "reversed_on": reversal.reversed_on}


def payment_summary(payment):
    receipt = getattr(payment, "receipt", None)
    return {
        "id": str(payment.pk),
        "amount": payment.amount.as_api(),
        "paid_on": payment.paid_on,
        "method": payment.method,
        "receipt": receipt.number if receipt else "",
        "lease": lease_summary(payment.lease),
        "organisation": organisation_of(payment),
        "reversal": reversal_of(payment),
    }


def charge_summary(invoice):
    return {
        "id": str(invoice.pk),
        "number": invoice.number,
        "kind": invoice.kind,
        "amount": invoice.amount.as_api(),
        "issue_date": invoice.issue_date,
        "due_date": invoice.due_date,
        "lease": lease_summary(invoice.lease),
        "organisation": organisation_of(invoice),
        "reversal": reversal_of(invoice),
    }
