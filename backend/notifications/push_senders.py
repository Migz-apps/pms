"""Sending a push to one device, chosen by settings.PUSH_SENDER: "log" (development, writes
to the server log), "memory" (tests) or "fcm" (Firebase Cloud Messaging, notifications.fcm).
SMS and WhatsApp come later as further channels, not senders."""

import enum
import logging
from dataclasses import dataclass, field
from typing import ClassVar

from django.conf import settings
from django.core.exceptions import ImproperlyConfigured

logger = logging.getLogger(__name__)

# Characters of a device's push address left visible in logs.
VISIBLE_ADDRESS_CHARACTERS = 4


class Outcome(enum.Enum):
    SENT = "sent"
    # The address no longer reaches an app (uninstalled, or data cleared): forget it.
    GONE = "gone"
    # Worth trying again later (network, quota, the service unavailable).
    RETRY = "retry"
    FAILED = "failed"


@dataclass(frozen=True)
class PushMessage:
    title: str
    body: str
    # The phone's notification channel (a notifications.kinds.Category).
    channel_id: str
    data: dict = field(default_factory=dict)


@dataclass(frozen=True)
class Result:
    outcome: Outcome
    error: str = ""


def masked(address):
    return "…" + address[-VISIBLE_ADDRESS_CHARACTERS:]


class LogSender:
    """Development only: writes what would be sent to the server log."""

    def send(self, address, message):
        logger.info("Push to %s: %s (%s)", masked(address), message.title, message.data)
        return Result(Outcome.SENT)


class MemorySender:
    """Tests only: keeps what would have been sent in `outbox`; `outcomes` answers chosen
    addresses with another outcome."""

    outbox: ClassVar[list] = []
    outcomes: ClassVar[dict] = {}

    def send(self, address, message):
        self.outbox.append((address, message))
        return Result(self.outcomes.get(address, Outcome.SENT))


def _fcm():
    from notifications.fcm import FcmSender

    return FcmSender()


SENDERS = {"log": LogSender, "memory": MemorySender, "fcm": _fcm}
DEVELOPMENT_SENDERS = frozenset({"log", "memory"})


def sender():
    return SENDERS[settings.PUSH_SENDER]()


def check_production_sender():
    """Called when the production server starts (config.wsgi)."""
    if not settings.DEBUG and settings.PUSH_SENDER in DEVELOPMENT_SENDERS:
        msg = (
            f'PUSH_SENDER is "{settings.PUSH_SENDER}", which only works in development. '
            'Set it to "fcm" with FCM_SERVICE_ACCOUNT_FILE before running in production.'
        )
        raise ImproperlyConfigured(msg)
