from sync.models import ChangeEvent, ChangeEventRecipient


def record_change(request, entity, record_id, kind, *, organisation_id, fields, recipient_ids):
    """Tell everyone involved about a change. The person who made it is always included,
    so for a payment both the payer and the receiver hear about it."""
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
    return event
