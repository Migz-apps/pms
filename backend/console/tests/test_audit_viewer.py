"""The audit log viewer: newest first, with names, filtered."""

import datetime

import pytest
from django.urls import reverse
from django.utils import timezone

from accounts.models import User
from audit import actions
from audit.services import record
from console.tests.conftest import console_client
from organisations.models import Organisation

pytestmark = pytest.mark.django_db

EVENTS = reverse("console-audit-events")


@pytest.fixture
def viewer(make_member):
    return console_client(make_member())


@pytest.fixture
def history():
    actor = User.objects.create_user(phone="+250788360001", full_name="Claude Owner")
    organisation = Organisation.objects.create(name="Nyamirambo Homes", country_id="RW")
    for action in (actions.BUILDING_CREATED, actions.PAYMENT_RECORDED, actions.PAYMENT_REVERSED):
        record(action, target=organisation, actor=actor, organisation=organisation)
    return actor, organisation


def actions_in(response):
    return [event["action"] for event in response.json()["results"]]


def test_events_come_newest_first_with_names(viewer, history):
    response = viewer.get(EVENTS, {"organisation": str(history[1].pk)})

    # IDs are time-ordered (events made in the same millisecond may come in any order).
    ids = [event["id"] for event in response.json()["results"]]
    assert ids == sorted(ids, reverse=True)
    assert set(actions_in(response)) == {
        actions.PAYMENT_REVERSED,
        actions.PAYMENT_RECORDED,
        actions.BUILDING_CREATED,
    }
    first = response.json()["results"][0]
    assert first["actor"] == {"id": str(history[0].pk), "full_name": "Claude Owner"}
    assert first["organisation"]["name"] == "Nyamirambo Homes"


def test_an_action_ending_with_a_dot_matches_the_whole_record(viewer, history):
    response = viewer.get(EVENTS, {"action": "payment.", "actor": str(history[0].pk)})

    assert set(actions_in(response)) == {actions.PAYMENT_REVERSED, actions.PAYMENT_RECORDED}


def test_events_are_filtered_by_day(viewer, history):
    tomorrow = timezone.localdate() + datetime.timedelta(days=1)

    assert actions_in(viewer.get(EVENTS, {"on_or_after": tomorrow.isoformat()})) == []


def test_the_filter_lists_every_action(viewer):
    names = viewer.get(reverse("console-audit-actions")).json()

    assert actions.PLATFORM_SIGNED_IN in names
    assert names == sorted(names)


def test_query_count_of_the_log(viewer, history, django_assert_num_queries):
    # Session, account, member, the page, people, organisations, then the session renewal.
    with django_assert_num_queries(9):
        response = viewer.get(EVENTS, {"organisation": str(history[1].pk)})

    assert len(response.json()["results"]) == 3
