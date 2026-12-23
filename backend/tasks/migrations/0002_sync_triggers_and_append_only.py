from django.db import migrations

from sync import triggers

TRACKED = (
    # (table, sync entity)
    ("tasks_task", "tasks"),
    ("tasks_taskupdate", "task_updates"),
    ("tasks_taskphoto", "task_photos"),
)

ATTACH = "".join(triggers.attach(table, entity, "id", "organisation_id") for table, entity in TRACKED)
DETACH = "".join(triggers.detach(table) for table, _ in TRACKED)

# A task's history: inserted, never changed or deleted, whatever the application code does.
APPEND_ONLY = """
CREATE OR REPLACE FUNCTION tasks_refuse_change() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
    RAISE EXCEPTION 'a task''s history is append-only (% on % refused)', TG_OP, TG_TABLE_NAME
        USING ERRCODE = 'insufficient_privilege';
END;
$$;
CREATE TRIGGER tasks_taskupdate_no_update_or_delete
    BEFORE UPDATE OR DELETE ON tasks_taskupdate
    FOR EACH ROW EXECUTE FUNCTION tasks_refuse_change();
"""

DROP_APPEND_ONLY = """
DROP TRIGGER IF EXISTS tasks_taskupdate_no_update_or_delete ON tasks_taskupdate;
DROP FUNCTION IF EXISTS tasks_refuse_change();
"""


class Migration(migrations.Migration):
    dependencies = [
        ("tasks", "0001_initial"),
        ("sync", "0005_refused_change_server_values"),
    ]

    operations = [
        migrations.RunSQL(ATTACH, reverse_sql=DETACH),
        migrations.RunSQL(APPEND_ONLY, reverse_sql=DROP_APPEND_ONLY),
    ]
