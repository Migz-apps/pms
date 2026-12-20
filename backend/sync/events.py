from sync.models import ChangeEvent, ChangeEventRecipient

# Called with (event, record, recipient IDs) after each change event is recorded, in the
# same transaction. The notifications app registers itself here (notifications.apps), so
# sync does not depend on it.
LISTENERS = []


def record_change(
    request, entity, record_id, kind, *, organisation_id, fields, recipient_ids, record=None
):
    """Tell everyone involved about a change. The person who made it is always included,
    so for a payment both the payer and the receiver hear about it. `record` is the changed
    record itself, for listeners that describe it."""
    user = getattr(request, "user", None)
    actor_id = user.pk if user is not None and user.is_authenticated else None
    event = ChangeEvent.objects.create(
        organisation_id=organisation_id,
        actor_id=actor_id,
        entity=entity,
        record_id=str(record_id),
        kind=kind,
        fields=sorted(fields),
    )
    recipients = {pk for pk in (*recipient_ids, actor_id) if pk is not None}
    ChangeEventRecipient.objects.bulk_create(
        ChangeEventRecipient(event=event, user_id=pk) for pk in recipients
    )
    for listener in LISTENERS:
        listener(event, record, recipients)
    return event
