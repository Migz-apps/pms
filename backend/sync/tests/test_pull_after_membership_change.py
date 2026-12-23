"""Someone who joins an organisation, or whose role there changes, after its records exist.

Rows written inside a test all share the test's transaction, so they would fit in one page.
These tests write theirs from a second thread, where each save commits at once with its own
transaction ID, as on a real server, and remove them at the end.
"""

import threading

import pytest
from django.db import connection

from accounts.models import User
from organisations.models import Membership, Organisation, Role
from properties.models import Building
from sync import pull as pull_module
from sync.models import SyncTombstone
from sync.tests.test_pull import pull

BUILDINGS = 3


def committed(work):
    """Runs `work` on its own database connection, each save committed at once."""
    outcome = {}

    def run():
        try:
            outcome["value"] = work()
        except Exception as error:  # Re-raised in the test's thread.
            outcome["error"] = error
        finally:
            connection.close()

    thread = threading.Thread(target=run)
    thread.start()
    thread.join()
    if "error" in outcome:
        raise outcome["error"]
    return outcome.get("value")


@pytest.fixture
def joined_later(client_for, monkeypatch):
    """A staff member who joined "Late Homes" after its buildings, and who also belongs to
    "Other Homes"; pages hold 2 rows."""

    def make():
        user = User.objects.create_user(phone="+250788990001")
        late = Organisation.objects.create(name="Late Homes", country_id="RW")
        other = Organisation.objects.create(name="Other Homes", country_id="RW")
        Membership.objects.create(organisation=other, user=user, role=Role.STAFF)
        for number in range(BUILDINGS):
            Building.objects.create(organisation=late, name=f"Late {number}", address="KG 1 Ave")
        membership = Membership.objects.create(organisation=late, user=user, role=Role.STAFF)
        return user, late, other, membership

    def remove():
        organisations = Organisation.objects.filter(name__in=("Late Homes", "Other Homes"))
        ids = list(organisations.values_list("pk", flat=True))
        Membership.objects.filter(organisation_id__in=ids).delete()
        Building.objects.filter(organisation_id__in=ids).delete()
        organisations.delete()
        SyncTombstone.objects.filter(organisation_id__in=ids).delete()

    monkeypatch.setattr(pull_module, "PAGE_LIMIT", 2)
    user, late, other, membership = committed(make)
    try:
        yield client_for(user), late, other, membership
    finally:
        committed(remove)
        committed(lambda: User.objects.filter(pk=user.pk).delete())


def pull_everything(client):
    """Pages from cursor 0 until the last one; (building names in order, final cursor)."""
    cursor, names = "0", []
    for _page in range(BUILDINGS + 3):
        body = pull(client, cursor)
        names += [building["name"] for building in body["changes"]["buildings"]]
        cursor = body["cursor"]
        if not body["has_more"]:
            return names, cursor
    raise AssertionError(f"Still more after {BUILDINGS + 3} pages: {names}")


@pytest.mark.django_db
def test_someone_who_joined_later_gets_each_record_once(joined_later):
    client, _late, _other, _membership = joined_later

    names, _cursor = pull_everything(client)

    assert sorted(names) == [f"Late {number}" for number in range(BUILDINGS)]


@pytest.mark.django_db
def test_a_membership_change_asks_the_phone_to_start_again(joined_later):
    client, late, other, membership = joined_later
    _names, cursor = pull_everything(client)
    assert pull(client, cursor)["reset"] == []

    committed(lambda: Membership.objects.filter(pk=membership.pk).update(role=Role.MANAGER))

    assert pull(client, cursor)["reset"] == [str(late.pk)]
    assert str(other.pk) in pull(client, cursor)["access"]["organisation_ids"]


@pytest.mark.django_db
def test_a_pull_from_the_start_never_asks_to_start_again(joined_later):
    client, *_ = joined_later

    assert pull(client, "0")["reset"] == []
