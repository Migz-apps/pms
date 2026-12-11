"""Idempotency-Key support for create requests (IETF draft "The Idempotency-Key HTTP Header
Field").

A POST sent with the header runs at most once per user and key. A retry with the same key
and the same request gets the original response again; the same key with a different
request is refused (422); a retry while the first request is still running is told to wait
(409). Keys are kept 50 days, long enough for changes queued on a phone that stayed offline.
"""

import hashlib
import json
import re
from datetime import timedelta

from django.core.files.uploadedfile import UploadedFile
from django.core.serializers.json import DjangoJSONEncoder
from django.db import IntegrityError, transaction
from django.utils import timezone
from django.utils.translation import gettext_lazy as _
from rest_framework import status
from rest_framework.exceptions import APIException, ValidationError
from rest_framework.response import Response

from core.api.errors import PROBLEM_CONTENT_TYPE
from core.models import IdempotencyRecord

IDEMPOTENCY_HEADER = "Idempotency-Key"
REPLAYED_HEADER = "Idempotent-Replayed"
KEY_FORMAT = re.compile(r"^[\x21-\x7e]{1,255}$")  # visible ASCII
KEY_LIFETIME = timedelta(days=50)
# A request still "in progress" after this long crashed before finishing: allow a retry.
ABANDONED_AFTER = timedelta(minutes=5)


class IdempotencyKeyReused(APIException):
    status_code = status.HTTP_422_UNPROCESSABLE_ENTITY
    default_detail = _("This Idempotency-Key was already used for a different request.")
    default_code = "idempotency_key_reused"


class RequestInProgress(APIException):
    status_code = status.HTTP_409_CONFLICT
    default_detail = _("A request with this Idempotency-Key is still being processed. Retry later.")
    default_code = "idempotency_request_in_progress"


class IdempotentCreateMixin:
    """For views with a create action. The header is optional: without it, requests run
    normally."""

    def create(self, request, *args, **kwargs):
        key = request.headers.get(IDEMPOTENCY_HEADER)
        if key is None:
            return super().create(request, *args, **kwargs)

        claimed = claim(request, key)
        if isinstance(claimed, Response):
            return claimed
        try:
            response = super().create(request, *args, **kwargs)
        except Exception as exc:
            try:
                response = self.handle_exception(exc)
            except Exception:
                claimed.delete()
                raise
        finish(claimed, response)
        return response


def claim(request, key):
    """Reserve `key` for this request, or return the stored response of an earlier one."""
    if not KEY_FORMAT.match(key):
        raise ValidationError(
            {IDEMPOTENCY_HEADER: _("Use 1 to 255 visible ASCII characters.")},
            code="invalid_idempotency_key",
        )
    fingerprint = request_fingerprint(request)
    now = timezone.now()
    with transaction.atomic():
        record = (
            IdempotencyRecord.objects.select_for_update().filter(user=request.user, key=key).first()
        )
        if record is not None and _is_stale(record, now):
            record.delete()
            record = None
        if record is None:
            try:
                with transaction.atomic():
                    return IdempotencyRecord.objects.create(
                        user=request.user,
                        key=key,
                        fingerprint=fingerprint,
                        state=IdempotencyRecord.State.IN_PROGRESS,
                        expires_at=now + KEY_LIFETIME,
                    )
            except IntegrityError:
                # Another request with this key claimed it a moment ago.
                raise RequestInProgress from None

    if record.fingerprint != fingerprint:
        raise IdempotencyKeyReused
    if record.state == IdempotencyRecord.State.IN_PROGRESS:
        raise RequestInProgress
    return replay(record)


def finish(record, response):
    """Store the response for retries. Server errors are not stored: the client may retry."""
    if response.status_code >= status.HTTP_500_INTERNAL_SERVER_ERROR:
        record.delete()
        return
    record.state = IdempotencyRecord.State.COMPLETED
    record.response_status = response.status_code
    record.response_body = response.data
    record.save(update_fields=("state", "response_status", "response_body", "updated_at"))


def replay(record):
    is_error = record.response_status >= status.HTTP_400_BAD_REQUEST
    return Response(
        record.response_body,
        status=record.response_status,
        headers={REPLAYED_HEADER: "true"},
        content_type=PROBLEM_CONTENT_TYPE if is_error else None,
    )


def request_fingerprint(request):
    payload = {
        "method": request.method,
        "path": request.get_full_path(),
        "body": _canonical_body(request.data),
    }
    canonical = json.dumps(payload, sort_keys=True, cls=DjangoJSONEncoder)
    return hashlib.sha256(canonical.encode()).hexdigest()


def _canonical_body(data):
    """JSON bodies as they are. Form bodies (such as photo uploads) list every value, with
    each uploaded file represented by its content, so a retried upload matches the first."""
    if not hasattr(data, "getlist"):
        return data
    return {
        key: [
            _file_digest(value) if isinstance(value, UploadedFile) else value
            for value in data.getlist(key)
        ]
        for key in data
    }


def _file_digest(upload):
    digest = hashlib.sha256()
    for chunk in upload.chunks():
        digest.update(chunk)
    # Leave the file ready to be read again by the view.
    upload.seek(0)
    return {"name": upload.name, "sha256": digest.hexdigest()}


def _is_stale(record, now):
    abandoned = (
        record.state == IdempotencyRecord.State.IN_PROGRESS
        and record.updated_at <= now - ABANDONED_AFTER
    )
    return record.expires_at <= now or abandoned
