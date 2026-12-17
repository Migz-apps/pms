import pytest
from django.urls import reverse
from django.utils import timezone

from billing.models import Receipt
from billing.tests.conftest import money

BILLING = reverse("my-billing")


def pay(landlord, lease, amount=100_000, **fields):
    response = landlord.client.post(
        reverse("payment-list"),
        {
            "lease": str(lease.pk),
            "amount": money(amount),
            "paid_on": "2027-01-06",
            "method": "mobile_money",
            "reference": "MP123",
            "note": "Paid at the gate, said the rest comes Friday",
            **fields,
        },
        format="json",
    )
    assert response.status_code == 201, response.json()
    return response.json()["id"]


@pytest.fixture
def renting(billed_lease, make_user, client_for):
    """The lease's tenant uses the app; returns their client."""
    billed_lease.tenant.user = make_user(landlord=False)
    billed_lease.tenant.save()
    return client_for(billed_lease.tenant.user)


def mine(client, organisation):
    response = client.get(BILLING, {"organisation": str(organisation.pk)})
    assert response.status_code == 200, response.json()
    return response.json()


@pytest.mark.django_db
def test_a_tenant_sees_their_charges_and_payments_with_receipts(landlord, billed_lease, renting):
    pay(landlord, billed_lease)

    shown = mine(renting, landlord.organisation)

    (rent,) = shown["invoices"]
    assert (rent["kind"], rent["amount"], rent["reversal"]) == ("rent", money(150_000), None)
    (payment,) = shown["payments"]
    assert payment["amount"] == money(100_000)
    assert payment["reference"] == "MP123"
    assert payment["receipt"]["number"] == Receipt.objects.get().number
    assert payment["receipt"]["balance_after"] == money(50_000)


@pytest.mark.django_db
def test_the_landlords_own_details_are_never_sent(landlord, billed_lease, renting):
    pay(landlord, billed_lease)

    shown = mine(renting, landlord.organisation)

    hidden = {"recorded_by", "made_at", "client_id"}
    (invoice,) = shown["invoices"]
    (payment,) = shown["payments"]
    # A charge's note says what it is for; a payment's note is the landlord's own.
    assert not hidden & set(invoice)
    assert not (hidden | {"note"}) & set(payment)
    assert "Friday" not in str(shown)


@pytest.mark.django_db
def test_reversed_records_are_shown_with_the_reason(landlord, billed_lease, renting):
    payment = pay(landlord, billed_lease)
    landlord.client.post(
        reverse("reversal-list"), {"payment": payment, "reason": "Recorded twice"}, format="json"
    )

    (shown,) = mine(renting, landlord.organisation)["payments"]

    assert shown["reversal"]["reason"] == "Recorded twice"


@pytest.mark.django_db
def test_other_tenants_money_is_never_shown(
    landlord, billed_lease, renting, make_building, make_unit, make_tenant, make_lease
):
    other = make_lease(
        make_unit(make_building(landlord.organisation, name="Other")),
        make_tenant(landlord.organisation, full_name="Eric"),
    )
    pay(landlord, other, amount=5_000)

    shown = mine(renting, landlord.organisation)

    assert {record["lease"] for record in shown["invoices"]} == {str(billed_lease.pk)}
    assert shown["payments"] == []


@pytest.mark.django_db
def test_only_the_landlord_asked_for(landlord, billed_lease, renting, make_organisation):
    elsewhere, _ = make_organisation()

    assert mine(renting, elsewhere) == {"invoices": [], "payments": []}


@pytest.mark.django_db
@pytest.mark.parametrize("gone", ["archived tenant record", "closed organisation"])
def test_nothing_once_the_tenant_record_or_landlord_is_gone(landlord, billed_lease, renting, gone):
    if gone == "archived tenant record":
        billed_lease.tenant.archived_at = timezone.now()
        billed_lease.tenant.save()
    else:
        landlord.organisation.closed_at = timezone.now()
        landlord.organisation.save()

    assert mine(renting, landlord.organisation)["invoices"] == []


@pytest.mark.django_db
def test_members_see_no_tenant_billing(landlord, billed_lease):
    assert mine(landlord.client, landlord.organisation)["invoices"] == []


@pytest.mark.django_db
@pytest.mark.parametrize("query", [{}, {"organisation": "not-an-id"}])
def test_the_landlord_must_be_named(renting, query):
    assert renting.get(BILLING, query).status_code == 400


@pytest.mark.django_db
def test_signed_out_callers_are_refused(client, landlord):
    response = client.get(BILLING, {"organisation": str(landlord.organisation.pk)})

    assert response.status_code == 401


@pytest.mark.django_db
def test_a_tenant_opens_their_receipt(landlord, billed_lease, renting):
    pay(landlord, billed_lease)
    receipt = Receipt.objects.get()

    response = renting.get(reverse("my-receipt-pdf", args=[receipt.pk]))

    assert response.status_code == 200
    assert response["Content-Type"] == "application/pdf"
    assert response["Cache-Control"] == "private, no-store"


@pytest.mark.django_db
def test_nobody_else_opens_a_tenants_receipt(
    landlord, billed_lease, renting, make_user, client_for
):
    pay(landlord, billed_lease)
    receipt = Receipt.objects.get()
    stranger = client_for(make_user(landlord=False))

    assert stranger.get(reverse("my-receipt-pdf", args=[receipt.pk])).status_code == 404
