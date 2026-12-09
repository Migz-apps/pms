"""Delivery of one-time codes, chosen by settings.SIGN_IN_CODE_SENDER. SMS and email
providers are added later behind this same switch."""

import logging
from typing import ClassVar

from django.conf import settings
from django.core.exceptions import ImproperlyConfigured

logger = logging.getLogger(__name__)

# Digits of a phone number left visible in logs.
VISIBLE_PHONE_DIGITS = 3


def masked(destination):
    """+250788123456 -> +250*******456; owner@example.com -> o***@example.com."""
    if "@" in destination:
        name, domain = destination.split("@", 1)
        return f"{name[:1]}***@{domain}"
    hidden = len(destination) - 4 - VISIBLE_PHONE_DIGITS
    return destination[:4] + "*" * hidden + destination[-VISIBLE_PHONE_DIGITS:]


class LogSender:
    """Development only: writes the code to the server log instead of sending it."""

    def send(self, destination, code):
        logger.info("One-time code for %s: %s", masked(destination), code)


class MemorySender:
    """Tests only: keeps what would have been sent in `outbox`."""

    outbox: ClassVar[list] = []

    def send(self, destination, code):
        self.outbox.append((destination, code))


SENDERS = {"log": LogSender, "memory": MemorySender}
# Senders that never reach a real phone or inbox.
DEVELOPMENT_SENDERS = frozenset({"log", "memory"})


def send_code(destination, code):
    SENDERS[settings.SIGN_IN_CODE_SENDER]().send(destination, code)


def check_production_sender():
    """Called when the production server starts (config.wsgi): codes must never be logged."""
    if not settings.DEBUG and settings.SIGN_IN_CODE_SENDER in DEVELOPMENT_SENDERS:
        msg = (
            f'SIGN_IN_CODE_SENDER is "{settings.SIGN_IN_CODE_SENDER}", which only works in '
            "development. Configure an SMS or email provider before running in production."
        )
        raise ImproperlyConfigured(msg)
