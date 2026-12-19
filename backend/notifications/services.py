"""Making notifications: one per recipient, in the transaction of the change they describe,
so a change that is rolled back takes its notifications with it."""

from contextlib import contextmanager
from contextvars import ContextVar

from django.utils import timezone

from notifications.models import Notification, NotificationDelivery

_muted = ContextVar("notifications_muted", default=False)


@contextmanager
def muted():
    """No notifications inside: a bulk import would otherwise send hundreds."""
    token = _muted.set(True)
    try:
        yield
    finally:
        _muted.reset(token)


def notify(recipient_ids, kind, values, *, organisation_id=None, target=None, event=None, key=""):
    """Notifications of `kind` for each of `recipient_ids`, waiting to be delivered on every
    channel. `target` is the (sync entity, record ID) a tap opens. With a `key`, a recipient
    who already had that notification gets nothing new. Returns the notifications made."""
    if _muted.get():
        return []
    recipient_ids = list(dict.fromkeys(pk for pk in recipient_ids if pk is not None))
    if key:
        already = set(
            Notification.objects.filter(recipient_id__in=recipient_ids, dedupe_key=key).values_list(
                "recipient_id", flat=True
            )
        )
        recipient_ids = [pk for pk in recipient_ids if pk not in already]
    entity, record_id = target or ("", "")
    made = [
        Notification.objects.create(
            recipient_id=pk,
            organisation_id=organisation_id,
            kind=kind,
            values=values,
            target_entity=entity,
            target_id=str(record_id),
            event=event,
            dedupe_key=key,
        )
        for pk in recipient_ids
    ]
    now = timezone.now()
    NotificationDelivery.objects.bulk_create(
        NotificationDelivery(
            notification=notification,
            channel=channel,
            next_attempt_at=now if channel == NotificationDelivery.Channel.PUSH else None,
        )
        for notification in made
        for channel in NotificationDelivery.Channel
    )
    return made
