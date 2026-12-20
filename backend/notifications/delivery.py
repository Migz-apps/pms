"""Delivering notifications. The inbox reaches phones through sync, and a pull confirms what
the phone already received. Pushes are sent by send_notifications (every minute in
production) to each signed-in device of the recipient, with retries."""

import datetime

from django.conf import settings
from django.db import transaction
from django.db.models import Q
from django.utils import timezone, translation

from accounts.models import DeviceToken
from notifications.kinds import CATEGORY_OF, PUSH_BODY, PUSH_TITLES
from notifications.models import NotificationDelivery
from notifications.push_senders import Outcome, PushMessage, sender

Channel, State = NotificationDelivery.Channel, NotificationDelivery.State
MAX_ATTEMPTS = 5
FIRST_RETRY = datetime.timedelta(minutes=1)
# A push this late is no longer news: the inbox still has it.
TOO_OLD = datetime.timedelta(days=1)
BATCH_SIZE = 200


def confirm_received(user, cursor):
    """The phone pulls with the cursor of its previous pull: every notification written
    before that cursor has reached it."""
    return NotificationDelivery.objects.filter(
        channel=Channel.INBOX,
        state=State.PENDING,
        notification__recipient=user,
        notification__sync_version__lt=cursor,
    ).update(state=State.DELIVERED, done_at=timezone.now())


def message_for(notification):
    recipient = notification.recipient
    with translation.override(recipient.preferred_language or settings.LANGUAGE_CODE):
        title, body = str(PUSH_TITLES[notification.kind]), str(PUSH_BODY)
    return PushMessage(
        title=title,
        body=body,
        channel_id=CATEGORY_OF[notification.kind],
        data={"notification_id": notification.pk, "kind": notification.kind},
    )


def reachable_devices(user, now):
    """Signed-in devices with a push address, unless notifications are known to be off."""
    return list(
        DeviceToken.objects.filter(Q(expiry__isnull=True) | Q(expiry__gt=now), user=user)
        .exclude(push_address="")
        .exclude(notifications_on=False)
    )


def send_due(now=None):
    """Sends the pushes now due; returns how many were looked at."""
    now = now or timezone.now()
    due = (
        NotificationDelivery.objects.filter(
            channel=Channel.PUSH, state=State.PENDING, next_attempt_at__lte=now
        )
        .select_related("notification__recipient")
        .order_by("next_attempt_at")[:BATCH_SIZE]
    )
    count = 0
    for delivery in due:
        with transaction.atomic():
            push(delivery, now)
        count += 1
    return count


def push(delivery, now):
    notification = delivery.notification
    delivery.attempts += 1
    if notification.created_at < now - TOO_OLD:
        _finish(delivery, State.EXPIRED)
        return
    devices = reachable_devices(notification.recipient, now)
    if not devices:
        _finish(delivery, State.NO_DEVICE)
        return
    message, push_sender = message_for(notification), sender()
    results = []
    for device in devices:
        result = push_sender.send(device.push_address, message)
        if result.outcome == Outcome.GONE:
            DeviceToken.objects.filter(pk=device.pk).update(push_address="")
        results.append(result)
    outcomes = {result.outcome for result in results}
    delivery.last_error = next((r.error for r in results if r.error), "")[:200]
    if Outcome.SENT in outcomes:
        _finish(delivery, State.SENT, done_at=now)
    elif Outcome.RETRY in outcomes and delivery.attempts < MAX_ATTEMPTS:
        delivery.next_attempt_at = now + FIRST_RETRY * 2 ** (delivery.attempts - 1)
        delivery.save()
    elif outcomes == {Outcome.GONE}:
        _finish(delivery, State.NO_DEVICE)
    else:
        _finish(delivery, State.FAILED)


def _finish(delivery, state, done_at=None):
    delivery.state = state
    delivery.done_at = done_at
    delivery.next_attempt_at = None
    delivery.save()
