"""Pull: everything the user may see that changed since their last cursor.

The cursor is a transaction ID. Only rows written by transactions that have finished are
returned (below the oldest transaction still running), so a save that started earlier but
commits later is picked up by the next pull instead of being skipped for ever.

When the caller's membership of an organisation changed after their cursor (they joined, or
their role changed), what they may see there changed too, also among records older than the
cursor. The pull then names that organisation under "reset": the phone drops its data and
pulls everything again from cursor 0, which pages through every record once.
"""

from django.db import connection
from django.db.models import Q

from organisations.models import Membership
from sync.handlers import HANDLERS
from sync.models import SyncTombstone

PAGE_LIMIT = 500


# Below the bound: every other transaction has finished. The oldest one still running, or
# else the next ID to be handed out. The caller's own transaction is left out of the bound:
# a pull writes nothing, so only tests (which run inside one transaction) have one.
SNAPSHOT_SQL = """
SELECT coalesce(
           (SELECT min(running::text::bigint) FROM pg_snapshot_xip(snapshot) AS running),
           pg_snapshot_xmax(snapshot)::text::bigint
       ),
       pg_current_xact_id_if_assigned()::text::bigint
FROM pg_current_snapshot() AS snapshot
"""


def snapshot_bounds():
    """(upper bound, own transaction ID or None)."""
    with connection.cursor() as cursor:
        cursor.execute(SNAPSHOT_SQL)
        return cursor.fetchone()


def version_window(cursor, upper, own):
    window = Q(sync_version__gte=cursor, sync_version__lt=upper)
    return window | Q(sync_version=own) if own is not None else window


def changed_rows(queryset, cursor, bounds):
    """Rows changed in [cursor, upper), oldest first.

    Returns (rows, next_cursor): when more than PAGE_LIMIT rows changed, the next cursor stops
    after the last version returned (rows sharing that version are all included).
    """
    upper, own = bounds
    window = version_window(cursor, upper, own)
    rows = list(queryset.filter(window).order_by("sync_version", "pk")[: PAGE_LIMIT + 1])
    if len(rows) <= PAGE_LIMIT:
        return rows, upper
    rows = rows[:PAGE_LIMIT]
    boundary = rows[-1].sync_version
    returned = {row.pk for row in rows}
    rows += [row for row in queryset.filter(sync_version=boundary) if row.pk not in returned]
    return rows, boundary + 1


def visible_handlers(user):
    """Everything for signed-in users; only public reference data (countries) otherwise, so
    a phone has country settings before anyone signs in."""
    return [
        (entity, handler)
        for entity, handler in HANDLERS.items()
        if user.is_authenticated or handler.public
    ]


def pull(request, cursor):
    user = request.user
    bounds = snapshot_bounds()
    upper, own = bounds
    memberships = list(
        Membership.objects.filter(user=user).values_list("organisation_id", "sync_version")
        if user.is_authenticated
        else []
    )
    organisation_ids = [organisation_id for organisation_id, _ in memberships]
    # Joined or role changed since the cursor. A pull from 0 sends everything anyway.
    reset = [
        org for org, version in memberships if cursor and version is not None and version >= cursor
    ]

    changes, next_cursor = {}, upper
    for entity, handler in visible_handlers(user):
        rows, entity_cursor = changed_rows(handler.queryset(user, organisation_ids), cursor, bounds)
        changes[entity] = [handler.representation(row, request) for row in rows]
        next_cursor = min(next_cursor, entity_cursor)

    deleted = {entity: [] for entity in HANDLERS}
    # Personal records (notifications) name their person where organisations go.
    owners = [*organisation_ids, user.pk] if user.is_authenticated else organisation_ids
    tombstones = SyncTombstone.objects.filter(
        Q(organisation_id__in=owners) | Q(organisation_id__isnull=True),
        version_window(cursor, next_cursor, own),
    ).values_list("entity", "record_id")
    for entity, record_id in tombstones:
        deleted.setdefault(entity, []).append(record_id)

    return {
        "cursor": str(next_cursor),
        "has_more": next_cursor < upper,
        "changes": changes,
        "deleted": deleted,
        # The phone removes the data of any organisation missing from this list.
        "access": {"organisation_ids": [str(org) for org in organisation_ids]},
        "reset": [str(org) for org in reset],
    }
