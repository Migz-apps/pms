import pytest
from django.contrib.auth.models import Permission
from django.urls import reverse

from accounts.models import User
from audit.models import AuditEvent
from ledger.balances import deposit_held
from tenancies import deposits
from tenancies.models import DepositEntry
from tenancies.tests.conftest import money, rwf

PASSWORD = "a-long-test-password"
CHANGELIST = reverse("admin:tenancies_depositentry_changelist")
EIGHT_DAYS_MS = 8 * 24 * 60 * 60 * 1000


@pytest.fixture
def old_entry(landlord, unit, tenant, make_lease, monkeypatch):
    """A deposit received more than 7 days ago: its owner can no longer reverse it."""
    lease = make_lease(unit, tenant)
    created = landlord.client.post(
        reverse("deposit-entry-list"),
        {
            "lease": str(lease.pk),
            "kind": "received",
            "amount": money(300_000),
            "entry_date": "2027-01-01",
        },
        format="json",
    ).json()
    later = deposits._now_ms() + EIGHT_DAYS_MS
    monkeypatch.setattr(deposits, "_now_ms", lambda: later)
    return DepositEntry.objects.get(pk=created["id"])


def reverse_in_admin(client, entry, reason="Recorded on the wrong lease"):
    return client.post(
        CHANGELIST,
        {"action": "reverse_entries", "_selected_action": [str(entry.pk)], "reason": reason},
        follow=True,
    )


@pytest.mark.django_db
def test_the_platform_team_reverses_an_old_entry_with_a_reason(client, old_entry):
    platform = User.objects.create_superuser(phone="+250722000001", password=PASSWORD)
    client.force_login(platform)

    response = reverse_in_admin(client, old_entry)

    assert response.status_code == 200
    reversal = DepositEntry.objects.get(kind="reversal")
    assert (reversal.reverses, reversal.recorded_by) == (old_entry, platform)
    assert deposit_held(old_entry.lease) == rwf(0)
    event = AuditEvent.objects.get(action="deposit.reversed")
    assert event.actor_id == platform.pk


@pytest.mark.django_db
def test_no_reason_no_reversal(client, old_entry):
    client.force_login(User.objects.create_superuser(phone="+250722000001", password=PASSWORD))

    reverse_in_admin(client, old_entry, reason="  ")

    assert not DepositEntry.objects.filter(kind="reversal").exists()


@pytest.mark.django_db
def test_other_staff_cannot_reverse(client, old_entry):
    staff = User.objects.create_user(phone="+250722000002", password=PASSWORD, is_staff=True)
    staff.user_permissions.add(Permission.objects.get(codename="view_depositentry"))
    client.force_login(staff)

    reverse_in_admin(client, old_entry)

    assert not DepositEntry.objects.filter(kind="reversal").exists()
