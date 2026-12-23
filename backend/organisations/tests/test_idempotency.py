from datetime import timedelta

import pytest
from django.core.management import call_command
from django.urls import reverse
from django.utils import timezone

from core.api.idempotency import ABANDONED_AFTER
from core.models import IdempotencyRecord
from organisations.models import Organisation
from organisations.views import OrganisationViewSet

URL = reverse("organisation-list")
PAYLOAD = {"name": "Flats", "country": "RW"}


def post(client, payload=PAYLOAD, key="key-1"):
    return client.post(URL, payload, format="json", HTTP_IDEMPOTENCY_KEY=key)


@pytest.fixture
def client(make_user, client_for):
    return client_for(make_user())


@pytest.mark.django_db
def test_a_retry_returns_the_first_response_without_acting_twice(client):
    first = post(client)
    retry = post(client)

    assert first.status_code == retry.status_code == 201
    assert retry.json() == first.json()
    assert retry["Idempotent-Replayed"] == "true"
    assert "Idempotent-Replayed" not in first
    assert Organisation.objects.count() == 1


@pytest.mark.django_db
def test_the_same_key_with_another_request_is_refused(client):
    post(client)

    response = post(client, payload={"name": "Other flats", "country": "RW"})

    assert response.status_code == 422
    assert response.json()["code"] == "idempotency_key_reused"
    assert Organisation.objects.count() == 1


@pytest.mark.django_db
def test_refused_requests_are_replayed_too(client):
    first = post(client, payload={"name": "Flats", "country": "ZZ"})
    retry = post(client, payload={"name": "Flats", "country": "ZZ"})

    assert first.status_code == retry.status_code == 400
    assert retry.json() == first.json()
    assert retry["Content-Type"] == "application/problem+json"


@pytest.mark.django_db
def test_a_retry_while_the_first_is_running_must_wait(client):
    post(client)
    IdempotencyRecord.objects.update(state=IdempotencyRecord.State.IN_PROGRESS)

    response = post(client)

    assert response.status_code == 409
    assert response.json()["code"] == "idempotency_request_in_progress"


@pytest.mark.django_db
def test_an_abandoned_request_can_be_retried(client):
    post(client)
    Organisation.objects.all().delete()
    IdempotencyRecord.objects.update(
        state=IdempotencyRecord.State.IN_PROGRESS,
        updated_at=timezone.now() - ABANDONED_AFTER - timedelta(seconds=1),
    )

    response = post(client)

    assert response.status_code == 201
    assert "Idempotent-Replayed" not in response


@pytest.mark.django_db
def test_keys_are_kept_fifty_days(client):
    post(client)
    record = IdempotencyRecord.objects.get()

    assert abs(record.expires_at - record.created_at - timedelta(days=50)) < timedelta(seconds=5)


@pytest.mark.django_db
def test_an_expired_key_starts_over(client):
    post(client)
    IdempotencyRecord.objects.update(expires_at=timezone.now() - timedelta(seconds=1))

    response = post(client)

    assert response.status_code == 201
    assert Organisation.objects.count() == 2


@pytest.mark.django_db
def test_keys_belong_to_one_user(make_user, client_for):
    post(client_for(make_user()))

    response = post(client_for(make_user()))

    assert response.status_code == 201
    assert Organisation.objects.count() == 2


@pytest.mark.django_db
def test_requests_without_a_key_run_normally(client):
    client.post(URL, PAYLOAD, format="json")
    client.post(URL, PAYLOAD, format="json")

    assert Organisation.objects.count() == 2
    assert not IdempotencyRecord.objects.exists()


@pytest.mark.django_db
@pytest.mark.parametrize("key", ["", "a" * 256, "has space", "accentué"])
def test_malformed_keys_are_refused(client, key):
    response = post(client, key=key)

    assert response.status_code == 400
    assert response.json()["errors"][0]["code"] == "invalid_idempotency_key"


@pytest.mark.django_db
def test_server_errors_are_not_stored_so_the_client_can_retry(client, monkeypatch):
    def crash(self, serializer):
        raise RuntimeError("boom")

    monkeypatch.setattr(OrganisationViewSet, "perform_create", crash)

    response = post(client)

    assert response.status_code == 500
    assert not IdempotencyRecord.objects.exists()


@pytest.mark.django_db
def test_member_invitations_accept_keys(make_organisation, make_user, client_for):
    organisation, owner = make_organisation()
    newcomer = make_user()
    client = client_for(owner, organisation)
    payload = {"contact": newcomer.phone, "role": "staff"}

    first = client.post(reverse("member-invitation-list"), payload, HTTP_IDEMPOTENCY_KEY="m-1")
    retry = client.post(reverse("member-invitation-list"), payload, HTTP_IDEMPOTENCY_KEY="m-1")

    assert first.status_code == retry.status_code == 201
    assert retry["Idempotent-Replayed"] == "true"


@pytest.mark.django_db
def test_purge_deletes_only_expired_keys(client):
    post(client, key="fresh")
    post(client, key="old")
    IdempotencyRecord.objects.filter(key="old").update(expires_at=timezone.now())

    call_command("purge_idempotency_keys")

    assert list(IdempotencyRecord.objects.values_list("key", flat=True)) == ["fresh"]
