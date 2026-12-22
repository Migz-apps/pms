"""Push: changes queued on the phone, applied one by one in order.

Each change has its own ID, kept like an idempotency key (50 days), so resending a batch
after a lost response never applies anything twice. Records created offline carry a
temporary ID; the server creates the real one and reports both, and later changes in the
same batch may refer to the temporary ID.
"""

import hashlib
import json
from dataclasses import dataclass, field

from django.core.serializers.json import DjangoJSONEncoder
from django.db import IntegrityError, transaction
from django.utils import timezone
from django.utils.translation import gettext_lazy as _
from rest_framework.exceptions import APIException

from core.api.errors import problem_parts
from core.api.idempotency import KEY_LIFETIME
from core.models import IdempotencyRecord
from sync import conflicts
from sync.events import record_change
from sync.handlers import HANDLERS
from sync.models import ChangeEvent, RefusedChange

KEY_PREFIX = "sync:"
APPLIED, CONFLICT, REJECTED = "applied", "conflict", "rejected"


@dataclass
class Batch:
    request: object
    sent_at: int
    now_ms: int = field(default_factory=lambda: conflicts.to_ms(timezone.now()))
    real_ids: dict = field(default_factory=dict)

    def resolve(self, record_id):
        return self.real_ids.get(record_id, record_id)


def push(request, sent_at, mutations):
    batch = Batch(request=request, sent_at=sent_at)
    return [apply_once(batch, mutation) for mutation in mutations]


def apply_once(batch, mutation):
    user = batch.request.user
    key = f"{KEY_PREFIX}{mutation['id']}"
    fingerprint = hashlib.sha256(
        json.dumps(mutation, sort_keys=True, cls=DjangoJSONEncoder).encode()
    ).hexdigest()
    stored = IdempotencyRecord.objects.filter(user=user, key=key).first()
    if stored is not None and stored.expires_at > timezone.now():
        if stored.fingerprint != fingerprint:
            return _rejected(
                mutation, "idempotency_key_reused", _("This change ID was already used.")
            )
        _remember_real_id(batch, mutation, stored.response_body)
        return stored.response_body

    try:
        with transaction.atomic():
            if stored is not None:
                stored.delete()
            result = _apply(batch, mutation)
            IdempotencyRecord.objects.create(
                user=user,
                key=key,
                fingerprint=fingerprint,
                state=IdempotencyRecord.State.COMPLETED,
                response_status=200,
                response_body=result,
                expires_at=timezone.now() + KEY_LIFETIME,
            )
    except APIException as exc:
        # Not stored: the same change may succeed later (for example once a role is granted).
        code, detail, errors = problem_parts(exc)
        handler = HANDLERS.get(mutation["entity"])
        if handler is not None:
            handler.refused(batch.request, mutation)
        return {
            **_rejected(mutation, code, detail, errors),
            **_current_record(batch, mutation),
        }
    except IntegrityError:
        return _rejected(
            mutation, "idempotency_request_in_progress", _("This change is already being applied.")
        )
    _remember_real_id(batch, mutation, result)
    return result


def _apply(batch, mutation):
    handler = HANDLERS[mutation["entity"]]
    request, op = batch.request, mutation["op"]
    fields = _with_real_ids(batch, handler, mutation["fields"])
    edit_ms = conflicts.edit_time_ms(batch.now_ms, batch.sent_at, mutation["edited_at"])

    if op == "create":
        handler.check_fields(fields, handler.creatable)
        values = {name: change.get("value") for name, change in fields.items()}
        if handler.keeps_client_id:
            values["client_id"] = mutation["record_id"]
        organisation_id = batch.resolve(mutation.get("organisation") or "")
        # Dated from its offline creation, so later edits from the same phone count as newer.
        with conflicts.edit_time(edit_ms):
            instance = handler.create(request, values, organisation_id)
        batch.real_ids[mutation["record_id"]] = str(instance.pk)
        return _result(mutation, APPLIED, handler, handler.get(request, instance.pk))

    instance = handler.get(request, batch.resolve(mutation["record_id"]))
    if op == "delete":
        record_id = str(instance.pk)
        handler.delete(request, instance)
        return {**_result(mutation, APPLIED), "record_id": record_id, "deleted": True}

    handler.check_fields(fields, handler.editable)
    current = handler.representation(instance, request)
    accepted, refused = conflicts.split_fields(
        instance, current, fields, edit_ms, handler.server_wins
    )
    if accepted:
        with conflicts.edit_time(edit_ms):
            handler.update(request, instance, accepted)
    if refused:
        event = record_change(
            request,
            handler.entity,
            instance.pk,
            ChangeEvent.Kind.REJECTED,
            organisation_id=getattr(instance, "organisation_id", instance.pk),
            fields=refused,
            recipient_ids=(),
            record=instance,
        )
        # Kept so the author can see what was not saved and apply it again (#71).
        RefusedChange.objects.create(
            event=event,
            author=request.user,
            values={name: fields[name].get("value") for name in refused},
            server_values={name: current.get(name) for name in refused},
        )
    result = _result(
        mutation, APPLIED if accepted else CONFLICT, handler, handler.get(request, instance.pk)
    )
    return {**result, "refused_fields": sorted(refused)}


def _with_real_ids(batch, handler, fields):
    """Link fields (such as a unit's building) may name a record created earlier in the same
    batch by its temporary ID: swap in the real one, in the new value and in the base."""
    resolved = dict(fields)
    for name in handler.references & resolved.keys():
        resolved[name] = {
            key: batch.resolve(value) if isinstance(value, str) else value
            for key, value in resolved[name].items()
        }
    return resolved


def _result(mutation, status, handler=None, instance=None):
    return {
        "id": str(mutation["id"]),
        "status": status,
        "entity": mutation["entity"],
        "temp_id": mutation["record_id"] if mutation["op"] == "create" else None,
        "record_id": str(instance.pk) if instance is not None else None,
        "record": handler.representation(instance, None) if instance is not None else None,
        "refused_fields": [],
        "error": None,
    }


def _rejected(mutation, code, detail, errors=()):
    return {
        **_result(mutation, REJECTED),
        "error": {"code": code, "detail": detail, "errors": list(errors)},
    }


def _current_record(batch, mutation):
    """The server's version of a record a refused change was about, so the phone can undo
    its local edit. Nothing for refused creations or records the user cannot see."""
    if mutation["op"] == "create":
        return {}
    handler = HANDLERS[mutation["entity"]]
    try:
        instance = handler.get(batch.request, batch.resolve(mutation["record_id"]))
    except APIException:
        return {}
    return {"record_id": str(instance.pk), "record": handler.representation(instance, None)}


def _remember_real_id(batch, mutation, result):
    if mutation["op"] == "create" and result.get("record_id"):
        batch.real_ids[mutation["record_id"]] = result["record_id"]
