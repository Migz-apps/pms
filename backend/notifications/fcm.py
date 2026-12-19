"""Firebase Cloud Messaging, through its HTTP v1 API, signed in with a service account
(settings.FCM_SERVICE_ACCOUNT_FILE, kept outside the repo). Devices are addressed by their
Firebase installation ID ("fid")."""

import json
from functools import cache

from django.conf import settings
from google.auth.exceptions import GoogleAuthError
from google.auth.transport.requests import AuthorizedSession
from google.oauth2 import service_account
from requests import RequestException

from notifications.push_senders import Outcome, Result

SCOPE = "https://www.googleapis.com/auth/firebase.messaging"
SEND_URL = "https://fcm.googleapis.com/v1/projects/{project}/messages:send"
TIMEOUT_SECONDS = 10
GONE_CODES = frozenset({"UNREGISTERED"})
RETRY_STATUSES = frozenset({429, 500, 502, 503, 504})
HTTP_OK, HTTP_NOT_FOUND = 200, 404


@cache
def _session(path):
    """One signed-in session per process; it renews its access token by itself."""
    with open(path, encoding="utf-8") as file:
        info = json.load(file)
    credentials = service_account.Credentials.from_service_account_info(info, scopes=[SCOPE])
    return AuthorizedSession(credentials), info["project_id"]


def body_for(address, message):
    return {
        "message": {
            "fid": address,
            "notification": {"title": message.title, "body": message.body},
            "android": {"priority": "HIGH", "notification": {"channel_id": message.channel_id}},
            # FCM carries data values as text only.
            "data": {key: str(value) for key, value in message.data.items()},
        }
    }


def _error_code(response):
    try:
        details = response.json().get("error", {}).get("details", [])
    except ValueError:
        return ""
    for detail in details:
        if "errorCode" in detail:
            return detail["errorCode"]
    return ""


def outcome_of(response):
    if response.status_code == HTTP_OK:
        return Result(Outcome.SENT)
    code = _error_code(response)
    if response.status_code == HTTP_NOT_FOUND or code in GONE_CODES:
        return Result(Outcome.GONE, code or "not found")
    error = f"{response.status_code} {code}".strip()
    if response.status_code in RETRY_STATUSES:
        return Result(Outcome.RETRY, error)
    return Result(Outcome.FAILED, error)


class FcmSender:
    def send(self, address, message):
        try:
            session, project = _session(str(settings.FCM_SERVICE_ACCOUNT_FILE))
            response = session.post(
                SEND_URL.format(project=project),
                json=body_for(address, message),
                timeout=TIMEOUT_SECONDS,
            )
        except (RequestException, GoogleAuthError) as error:
            return Result(Outcome.RETRY, type(error).__name__)
        return outcome_of(response)
