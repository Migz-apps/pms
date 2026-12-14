from django.db import migrations

from sync import triggers

TRACKED = (
    # (table, sync entity)
    ("tenancies_tenant", "tenants"),
    ("tenancies_lease", "leases"),
    ("tenancies_depositentry", "deposit_entries"),
    ("tenancies_leasedocument", "lease_documents"),
)

ATTACH = "".join(triggers.attach(table, entity, "id", "organisation_id") for table, entity in TRACKED)
DETACH = "".join(triggers.detach(table) for table, _ in TRACKED)

# Deposit entries are money records: inserted, never changed or deleted, whatever the
# application code does. A mistake is corrected with a new entry, as in the ledger.
APPEND_ONLY = """
CREATE OR REPLACE FUNCTION deposit_entry_refuse_change() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
    RAISE EXCEPTION 'deposit entries are append-only (% refused)', TG_OP
        USING ERRCODE = 'insufficient_privilege';
END;
$$;

CREATE TRIGGER deposit_entry_no_update_or_delete
    BEFORE UPDATE OR DELETE ON tenancies_depositentry
    FOR EACH ROW EXECUTE FUNCTION deposit_entry_refuse_change();
"""

DROP_APPEND_ONLY = """
DROP TRIGGER IF EXISTS deposit_entry_no_update_or_delete ON tenancies_depositentry;
DROP FUNCTION IF EXISTS deposit_entry_refuse_change();
"""


class Migration(migrations.Migration):
    dependencies = [
        ("tenancies", "0001_initial"),
        ("sync", "0002_triggers"),
    ]

    operations = [
        migrations.RunSQL(ATTACH, reverse_sql=DETACH),
        migrations.RunSQL(APPEND_ONLY, reverse_sql=DROP_APPEND_ONLY),
    ]
