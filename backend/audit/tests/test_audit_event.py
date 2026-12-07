import pytest
from django.db import DatabaseError, IntegrityError, connection, transaction
from django.test import RequestFactory

from accounts.models import User
from audit.models import AuditEvent, PaymentStatus
from audit.services import changes_between, record
from core.money import Money


@pytest.fixture
def user(db):
    return User.objects.create_user(phone="+250788123456")


@pytest.fixture
def event(user):
    return record("test.happened", target=user)


@pytest.mark.django_db
def test_record_takes_actor_request_id_and_ip_from_the_request(user):
    request = RequestFactory().post("/", REMOTE_ADDR="196.12.0.7")
    request.user = user
    request.request_id = "req-123"

    event = record("test.happened", target=user, request=request, changes={"x": [1, 2]})

    event.refresh_from_db()
    assert event.action == "test.happened"
    assert event.actor_id == user.id
    assert event.target_type == "accounts.user"
    assert event.target_id == str(user.id)
    assert event.changes == {"x": [1, 2]}
    assert event.request_id == "req-123"
    assert event.ip_address == "196.12.0.7"
    assert event.occurred_at is not None


@pytest.mark.django_db
def test_system_events_have_no_actor(user):
    event = record("test.happened", target=user)

    assert event.actor_id is None
    assert event.request_id == ""
    assert event.ip_address is None


@pytest.mark.django_db
def test_money_events_keep_amount_parties_and_status(user):
    landlord = User.objects.create_user(phone="+250722123456")

    event = record(
        "payment.recorded",
        target=user,
        amount=Money.parse("150000.50", "RWF"),
        payer=user,
        receiver=landlord,
        payment_reference="MOMO-2026-0001",
        payment_status=PaymentStatus.RECORDED,
    )

    event.refresh_from_db()
    assert event.amount == Money.parse("150000.50", "RWF")
    assert event.payer_id == user.id
    assert event.receiver_id == landlord.id
    assert event.payment_reference == "MOMO-2026-0001"
    assert event.payment_status == "recorded"


@pytest.mark.django_db
def test_an_amount_always_has_a_currency(user):
    with pytest.raises(IntegrityError), transaction.atomic():
        AuditEvent.objects.create(
            action="payment.recorded",
            target_type="accounts.user",
            target_id=str(user.id),
            amount_hundredths=100,
        )


@pytest.mark.django_db
def test_events_cannot_be_changed(event):
    with pytest.raises(DatabaseError, match="append-only"), transaction.atomic():
        AuditEvent.objects.filter(pk=event.pk).update(action="tampered")

    event.action = "tampered"
    with pytest.raises(DatabaseError, match="append-only"), transaction.atomic():
        event.save()


@pytest.mark.django_db
def test_events_cannot_be_deleted(event):
    with pytest.raises(DatabaseError, match="append-only"), transaction.atomic():
        AuditEvent.objects.filter(pk=event.pk).delete()

    assert AuditEvent.objects.filter(pk=event.pk).exists()


@pytest.mark.django_db
def test_table_cannot_be_emptied(event):
    with pytest.raises(DatabaseError, match="append-only"), transaction.atomic():
        connection.cursor().execute("TRUNCATE audit_auditevent")

    assert AuditEvent.objects.filter(pk=event.pk).exists()


@pytest.mark.django_db
def test_only_the_test_suite_setting_allows_emptying_the_table(event):
    with transaction.atomic(), connection.cursor() as cursor:
        cursor.execute("SET LOCAL pms.allow_audit_truncate = 'on'")
        cursor.execute("TRUNCATE audit_auditevent")

        assert not AuditEvent.objects.exists()


def test_changes_between_lists_only_what_differs():
    assert changes_between({"a": 1, "b": 2}, {"a": 1, "b": 3}) == {"b": [2, 3]}
    assert changes_between({}, {"name": "X"}) == {"name": [None, "X"]}
    assert changes_between({"name": "X"}, {}) == {"name": ["X", None]}
    assert changes_between({"a": 1}, {"a": 1}) == {}
