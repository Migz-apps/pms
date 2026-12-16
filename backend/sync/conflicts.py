"""Which offline edits win.

Phone clocks cannot be trusted, so the server never uses the phone's time of day. The phone
sends when each edit was made and when it sent the batch, both by its own clock; only the
difference (how long ago the edit was made) is used, measured back from the server's clock.
The newer edit wins, field by field; a record created offline dates from that offline
creation, so edits its phone made before syncing are newer. Server-wins fields (money,
roles) only change when the server still has the value the phone started from; the same
applies when the phone's timing does not add up, so a doubtful edit never overrides
someone else's change.
"""

from contextlib import contextmanager

from django.db import connection


def to_ms(moment):
    return int(moment.timestamp() * 1000)


def edit_time_ms(now_ms, sent_at, edited_at):
    """Server time (ms) of an offline edit, or None when the phone's timing does not add up
    (edited after it was sent, e.g. its clock was changed in between)."""
    elapsed = sent_at - edited_at
    if elapsed < 0:
        return None
    return now_ms - elapsed


def split_fields(instance, current, fields, edit_ms, server_wins):
    """({field: new value} to apply, [fields refused]) for an offline update.

    `current` is the record as the API shows it; `fields` maps each field to
    {"value": new value, "base": the value the phone had before the edit}.
    """
    accepted, refused = {}, []
    created_ms = to_ms(instance.created_at)
    for name, change in fields.items():
        if name in server_wins or edit_ms is None:
            wins = current.get(name) == change.get("base")
        else:
            column = instance._meta.get_field(name).column
            wins = edit_ms > instance.field_changed_at.get(column, created_ms)
        if wins:
            accepted[name] = change["value"]
        else:
            refused.append(name)
    return accepted, refused


def current_edit_ms():
    """The server time (ms) of the offline edit sync is applying now, or None outside sync
    or when the phone's timing did not add up."""
    with connection.cursor() as cursor:
        cursor.execute("SELECT nullif(current_setting('pms.sync_edit_ms', true), '')")
        value = cursor.fetchone()[0]
    return None if value is None else int(value)


@contextmanager
def edit_time(edit_ms):
    """Make the database stamp changed fields with the offline edit time (see sync.triggers)."""
    if edit_ms is None:
        yield
        return
    with connection.cursor() as cursor:
        cursor.execute("SELECT set_config('pms.sync_edit_ms', %s, true)", [str(edit_ms)])
    try:
        yield
    finally:
        with connection.cursor() as cursor:
            cursor.execute("SELECT set_config('pms.sync_edit_ms', '', true)")
