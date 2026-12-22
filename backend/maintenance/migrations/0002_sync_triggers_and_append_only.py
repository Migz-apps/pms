from django.db import migrations

from sync import triggers

TRACKED = (
    # (table, sync entity)
    ("maintenance_repairrequest", "repair_requests"),
    ("maintenance_repairupdate", "repair_updates"),
    ("maintenance_repairphoto", "repair_photos"),
)

ATTACH = "".join(triggers.attach(table, entity, "id", "organisation_id") for table, entity in TRACKED)
DETACH = "".join(triggers.detach(table) for table, _ in TRACKED)

# A repair's history: inserted, never changed or deleted, whatever the application code does.
APPEND_ONLY = """
CREATE OR REPLACE FUNCTION maintenance_refuse_change() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
    RAISE EXCEPTION 'a repair''s history is append-only (% on % refused)', TG_OP, TG_TABLE_NAME
        USING ERRCODE = 'insufficient_privilege';
END;
$$;
CREATE TRIGGER maintenance_repairupdate_no_update_or_delete
    BEFORE UPDATE OR DELETE ON maintenance_repairupdate
    FOR EACH ROW EXECUTE FUNCTION maintenance_refuse_change();
"""

DROP_APPEND_ONLY = """
DROP TRIGGER IF EXISTS maintenance_repairupdate_no_update_or_delete ON maintenance_repairupdate;
DROP FUNCTION IF EXISTS maintenance_refuse_change();
"""


class Migration(migrations.Migration):
    dependencies = [
        ("maintenance", "0001_initial"),
        ("sync", "0003_offline_creation_times"),
    ]

    operations = [
        migrations.RunSQL(ATTACH, reverse_sql=DETACH),
        migrations.RunSQL(APPEND_ONLY, reverse_sql=DROP_APPEND_ONLY),
    ]
