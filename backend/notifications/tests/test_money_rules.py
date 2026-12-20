"""Who hears about charges, payments, reversals and deposits (the table agreed in step 11)."""

import pytest
from django.urls import reverse

from notifications.kinds import Kind
from notifications.models import Notification, NotificationDelivery
from notifications.tests.conftest import inbox, kinds, money


def pay(client, lease, amount=100_000):
    body = {
        "lease": str(lease.pk),
        "amount": money(amount),
        "paid_on": "2027-01-06",
        "method": "mobile_money",
    }
    response = client.post(reverse("payment-list"), body, format="json")
    assert response.status_code == 201, response.json()
    return response.json()["id"]


def add_charge(client, lease, amount=20_000):
    body = {
        "lease": str(lease.pk),
        "kind": "service_charge",
        "amount": money(amount),
        "due_date": "2027-01-10",
    }
    response = client.post(reverse("invoice-list"), body, format="json")
    assert response.status_code == 201, response.json()


@pytest.mark.django_db
def test_rent_invoices_tell_the_tenant_only(renter, manager, landlord, billed_lease):
    (issued,) = inbox(renter, Kind.CHARGE_ISSUED)

    assert issued.values["charge_kind"] == "rent"
    assert issued.values["amount"] == money(150_000)
    assert issued.values["audience"] == "tenant"
    assert issued.values["place"] == "Kigali Heights · A1"
    assert (issued.target_entity, issued.target_id) == ("leases", str(billed_lease.pk))
    assert inbox(manager) == inbox(landlord.owner) == []


@pytest.mark.django_db
def test_a_payment_tells_the_tenant_and_other_managers_never_the_recorder(
    renter, manager, landlord, billed_lease
):
    payment_id = pay(landlord.client, billed_lease)

    (to_tenant,) = inbox(renter, Kind.PAYMENT_RECORDED)
    (to_manager,) = inbox(manager, Kind.PAYMENT_RECORDED)
    assert (to_tenant.values["audience"], to_manager.values["audience"]) == ("tenant", "manager")
    assert to_tenant.values["amount"] == money(100_000)
    assert to_tenant.target_id == payment_id
    assert inbox(landlord.owner) == []


@pytest.mark.django_db
def test_a_charge_added_by_hand_tells_the_tenant_and_other_managers(
    renter, manager, landlord, billed_lease
):
    add_charge(landlord.client, billed_lease)

    assert [n.values["charge_kind"] for n in inbox(renter, Kind.CHARGE_ISSUED)] == [
        "rent",
        "service_charge",
    ]
    (to_manager,) = inbox(manager, Kind.CHARGE_ISSUED)
    assert to_manager.values["charge_kind"] == "service_charge"


@pytest.mark.django_db
def test_a_charge_already_paid_from_credit_is_not_announced(renter, landlord, billed_lease):
    pay(landlord.client, billed_lease, amount=300_000)

    add_charge(landlord.client, billed_lease)

    assert [n.values["charge_kind"] for n in inbox(renter, Kind.CHARGE_ISSUED)] == ["rent"]


@pytest.mark.django_db
def test_a_reversal_tells_the_tenant_why(renter, manager, landlord, billed_lease):
    payment_id = pay(landlord.client, billed_lease)

    landlord.client.post(
        reverse("reversal-list"), {"payment": payment_id, "reason": "Recorded twice"}, format="json"
    )

    (reversed_,) = inbox(renter, Kind.RECORD_REVERSED)
    assert reversed_.values["reversed"] == "payment"
    assert reversed_.values["reason"] == "Recorded twice"
    assert len(inbox(manager, Kind.RECORD_REVERSED)) == 1


@pytest.mark.django_db
def test_deposit_reasons_are_told_only_for_deductions(renter, landlord, billed_lease):
    for kind, reason in (("received", ""), ("deduction", "Broken window")):
        body = {
            "lease": str(billed_lease.pk),
            "kind": kind,
            "amount": money(50_000),
            "entry_date": "2027-01-06",
            "reason": reason,
        }
        response = landlord.client.post(reverse("deposit-entry-list"), body, format="json")
        assert response.status_code == 201, response.json()

    received, deduction = inbox(renter, Kind.DEPOSIT_RECORDED)
    assert "reason" not in received.values
    assert deduction.values["reason"] == "Broken window"


@pytest.mark.django_db
def test_a_tenant_without_an_account_is_not_notified(manager, landlord, billed_lease):
    pay(landlord.client, billed_lease)

    assert kinds(manager) == [Kind.PAYMENT_RECORDED]
    assert not Notification.objects.exclude(recipient=manager).exists()


@pytest.mark.django_db
def test_every_notification_waits_for_the_inbox_and_a_push(renter, billed_lease):
    (issued,) = inbox(renter)

    deliveries = {
        d.channel: d.state for d in NotificationDelivery.objects.filter(notification=issued)
    }
    assert deliveries == {"inbox": "pending", "push": "pending"}


@pytest.mark.django_db
def test_no_contact_details_ever_travel_with_a_notification(
    renter, landlord, make_tenant, billed_lease
):
    billed_lease.tenant.phone = "+250788123456"
    billed_lease.tenant.email = "aline@example.com"
    billed_lease.tenant.save()

    pay(landlord.client, billed_lease)

    for notification in Notification.objects.all():
        text = str(notification.values)
        assert "788123456" not in text
        assert "aline@example.com" not in text
