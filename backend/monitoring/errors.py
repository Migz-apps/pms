"""Errors and crashes, grouped: occurrences of the same kind of error at the same place in our
code share a group (ErrorGroup), followed until someone marks it resolved."""

import hashlib
from dataclasses import dataclass

from django.db import connections
from django.utils import timezone

from monitoring.models import ErrorEvent
from monitoring.recording import MONITORING_DB, never_fails
from monitoring.scrub import scrubbed

# Frames of our own code that identify where an error happened. Line numbers are left out,
# so an unrelated edit to the same file does not start a new group.
FINGERPRINT_FRAMES = 3
MESSAGE_LIMIT = 2000
STACK_LIMIT = 20_000
TITLE_LIMIT = 300
LOCATION_LIMIT = 300
ENDPOINT_LIMIT = 200

# One query whatever happened before: a new group, a further occurrence, or one after the
# group was resolved (it opens again and says when it came back).
UPSERT_GROUP = """
INSERT INTO monitoring_errorgroup AS g (
    source, fingerprint, kind, title, location, first_seen_at, last_seen_at,
    occurrences, status, created_at, updated_at
)
VALUES (%(source)s, %(fingerprint)s, %(kind)s, %(title)s, %(location)s, %(seen)s, %(seen)s,
        1, 'open', %(now)s, %(now)s)
ON CONFLICT (source, fingerprint) DO UPDATE SET
    title = EXCLUDED.title,
    location = EXCLUDED.location,
    last_seen_at = GREATEST(g.last_seen_at, EXCLUDED.last_seen_at),
    occurrences = g.occurrences + 1,
    came_back_at = CASE
        WHEN g.status = 'resolved' AND EXCLUDED.last_seen_at > g.resolved_at
        THEN EXCLUDED.last_seen_at ELSE g.came_back_at END,
    status = CASE
        WHEN g.status = 'resolved' AND EXCLUDED.last_seen_at > g.resolved_at
        THEN 'open' ELSE g.status END,
    updated_at = EXCLUDED.updated_at
RETURNING id
"""


@dataclass(frozen=True)
class Occurrence:
    """One error, as reported by the server or an app, before it is stored."""

    source: str
    kind: str
    message: str = ""
    stack: str = ""
    # Our own code's frames, innermost first, without line numbers ("module:function").
    frames: tuple[str, ...] = ()
    location: str = ""
    occurred_at: object = None
    request_id: str = ""
    endpoint: str = ""
    app_version: str = ""
    app_build: int | None = None
    user_id: object = None


def fingerprint(occurrence):
    parts = (occurrence.source, occurrence.kind, *occurrence.frames[:FINGERPRINT_FRAMES])
    return hashlib.sha256("|".join(parts).encode()).hexdigest()


@never_fails
def record(occurrence):
    """Store `occurrence` in its group; returns the group's ID."""
    now = timezone.now()
    seen = min(occurrence.occurred_at or now, now)
    message = scrubbed(occurrence.message, MESSAGE_LIMIT)
    with connections[MONITORING_DB].cursor() as cursor:
        cursor.execute(
            UPSERT_GROUP,
            {
                "source": occurrence.source,
                "fingerprint": fingerprint(occurrence),
                "kind": occurrence.kind[:200],
                "title": (message.splitlines() or [""])[0][:TITLE_LIMIT],
                "location": occurrence.location[:LOCATION_LIMIT],
                "seen": seen,
                "now": now,
            },
        )
        group_id = cursor.fetchone()[0]
    ErrorEvent.objects.using(MONITORING_DB).create(
        group_id=group_id,
        occurred_at=seen,
        message=message,
        stack=scrubbed(occurrence.stack, STACK_LIMIT),
        request_id=occurrence.request_id[:64],
        endpoint=occurrence.endpoint[:ENDPOINT_LIMIT],
        app_version=occurrence.app_version[:32],
        app_build=occurrence.app_build,
        user_id=occurrence.user_id,
    )
    return group_id
