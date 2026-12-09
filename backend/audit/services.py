from audit.models import AuditEvent


def record(
    action,
    *,
    target,
    request=None,
    actor=None,
    organisation=None,
    changes=None,
    amount=None,
    payer=None,
    receiver=None,
    payment_reference="",
    payment_status="",
):
    """Write one audit event. Call it inside the same transaction as the change it records,
    so an event exists exactly when the change does.

    `target` is the record acted on; `changes` maps field names to [before, after].
    Money events also pass `amount` (Money), `payer`, `receiver`, a payment reference and a
    status. The actor, request ID and IP address come from `request` when given; pass
    `actor` when the person acting is not the request's user yet (for example at sign-in).
    """
    user = actor or getattr(request, "user", None)
    event = AuditEvent(
        action=action,
        actor_id=user.pk if user is not None and user.is_authenticated else None,
        organisation_id=organisation.pk if organisation is not None else None,
        target_type=target._meta.label_lower,
        target_id=str(target.pk),
        changes=changes or {},
        payer_id=payer.pk if payer is not None else None,
        receiver_id=receiver.pk if receiver is not None else None,
        payment_reference=payment_reference,
        payment_status=payment_status,
        request_id=getattr(request, "request_id", "") if request is not None else "",
        ip_address=request.META.get("REMOTE_ADDR") if request is not None else None,
    )
    event.amount = amount
    event.save(force_insert=True)
    return event


def changes_between(before, after):
    """{"field": [old, new]} for every field whose value differs between two snapshots.

    Pass {} as `before` for a creation and as `after` for a deletion.
    """
    return {
        field: [before.get(field), after.get(field)]
        for field in sorted(before.keys() | after.keys())
        if before.get(field) != after.get(field)
    }
