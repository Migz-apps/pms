"""The Firebase sender, with Google's answers faked: tests never reach the network."""

import pytest
from requests import ConnectionError as RequestsConnectionError

from notifications import fcm
from notifications.push_senders import Outcome, PushMessage

MESSAGE = PushMessage(
    title="Rent reminder",
    body="Open the app to see the details.",
    channel_id="reminders",
    data={"notification_id": 7, "kind": "rent_due"},
)


class Answer:
    def __init__(self, status_code, body=None):
        self.status_code = status_code
        self._body = body

    def json(self):
        if self._body is None:
            raise ValueError
        return self._body


def error(status, code):
    return Answer(
        status,
        {"error": {"details": [{"@type": "type.googleapis.com/FcmError", "errorCode": code}]}},
    )


class FakeSession:
    def __init__(self, answer):
        self.answer = answer
        self.sent = []

    def post(self, url, json, timeout):
        if isinstance(self.answer, Exception):
            raise self.answer
        self.sent.append((url, json))
        return self.answer


@pytest.fixture
def session(monkeypatch, settings):
    settings.FCM_SERVICE_ACCOUNT_FILE = "service-account.json"
    fake = FakeSession(Answer(200, {"name": "projects/pms-dev/messages/1"}))
    monkeypatch.setattr(fcm, "_session", lambda path: (fake, "pms-dev"))
    return fake


def test_the_message_goes_to_the_installation_id_with_its_channel(session):
    result = fcm.FcmSender().send("fid-phone-1", MESSAGE)

    assert result.outcome == Outcome.SENT
    ((url, body),) = session.sent
    assert url == "https://fcm.googleapis.com/v1/projects/pms-dev/messages:send"
    message = body["message"]
    assert message["fid"] == "fid-phone-1"
    assert message["android"] == {"priority": "HIGH", "notification": {"channel_id": "reminders"}}
    assert message["data"] == {"notification_id": "7", "kind": "rent_due"}


@pytest.mark.parametrize(
    ("answer", "outcome"),
    [
        (error(404, "UNREGISTERED"), Outcome.GONE),
        (Answer(404), Outcome.GONE),
        (error(429, "QUOTA_EXCEEDED"), Outcome.RETRY),
        (Answer(503), Outcome.RETRY),
        (error(400, "INVALID_ARGUMENT"), Outcome.FAILED),
        (error(403, "SENDER_ID_MISMATCH"), Outcome.FAILED),
    ],
)
def test_googles_answers(session, answer, outcome):
    session.answer = answer

    assert fcm.FcmSender().send("fid-phone-1", MESSAGE).outcome == outcome


def test_no_connection_is_tried_again(session):
    session.answer = RequestsConnectionError()

    result = fcm.FcmSender().send("fid-phone-1", MESSAGE)

    assert (result.outcome, result.error) == (Outcome.RETRY, "ConnectionError")
