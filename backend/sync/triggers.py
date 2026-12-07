"""SQL for the sync triggers. Migrations call these; keep the output stable once released,
because past migrations depend on it."""

# Time of an edit: the offline edit time while sync applies a change (pms.sync_edit_ms,
# set per change, see sync.conflicts), otherwise now.
CREATE_FUNCTIONS = """
CREATE OR REPLACE FUNCTION sync_track_change() RETURNS trigger
LANGUAGE plpgsql AS $$
DECLARE
    edit_ms bigint := coalesce(
        nullif(current_setting('pms.sync_edit_ms', true), '')::bigint,
        (extract(epoch FROM clock_timestamp()) * 1000)::bigint
    );
    changed jsonb;
BEGIN
    NEW.sync_version := pg_current_xact_id()::text::bigint;
    IF TG_OP = 'INSERT' THEN
        NEW.field_changed_at := '{}'::jsonb;
        RETURN NEW;
    END IF;
    SELECT coalesce(jsonb_object_agg(new_row.key, edit_ms), '{}'::jsonb) INTO changed
    FROM jsonb_each(to_jsonb(NEW)) AS new_row
    JOIN jsonb_each(to_jsonb(OLD)) AS old_row USING (key)
    WHERE new_row.value IS DISTINCT FROM old_row.value
      AND new_row.key NOT IN ('sync_version', 'field_changed_at', 'created_at', 'updated_at');
    NEW.field_changed_at := coalesce(OLD.field_changed_at, '{}'::jsonb) || changed;
    RETURN NEW;
END;
$$;

-- Arguments: sync entity name, primary key column, organisation column ('' if none).
CREATE OR REPLACE FUNCTION sync_record_deletion() RETURNS trigger
LANGUAGE plpgsql AS $$
DECLARE
    old_row jsonb := to_jsonb(OLD);
BEGIN
    INSERT INTO sync_synctombstone
        (id, entity, record_id, organisation_id, sync_version, deleted_at)
    VALUES (
        uuid_generate_v7(),
        TG_ARGV[0],
        old_row ->> TG_ARGV[1],
        CASE WHEN TG_ARGV[2] = '' THEN NULL ELSE (old_row ->> TG_ARGV[2])::uuid END,
        pg_current_xact_id()::text::bigint,
        now()
    );
    RETURN OLD;
END;
$$;
"""

DROP_FUNCTIONS = """
DROP FUNCTION IF EXISTS sync_record_deletion();
DROP FUNCTION IF EXISTS sync_track_change();
"""


def attach(table, entity, pk_column="id", organisation_column=""):
    """SQL that makes `table` sync-tracked."""
    return f"""
CREATE TRIGGER sync_track_change
    BEFORE INSERT OR UPDATE ON {table}
    FOR EACH ROW EXECUTE FUNCTION sync_track_change();
CREATE TRIGGER sync_record_deletion
    AFTER DELETE ON {table}
    FOR EACH ROW EXECUTE FUNCTION
        sync_record_deletion('{entity}', '{pk_column}', '{organisation_column}');
"""


def detach(table):
    return f"""
DROP TRIGGER IF EXISTS sync_record_deletion ON {table};
DROP TRIGGER IF EXISTS sync_track_change ON {table};
"""
