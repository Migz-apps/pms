from django.db import migrations

from sync import triggers

TRACKED = (
    # (table, sync entity)
    ("billing_invoice", "invoices"),
    ("billing_payment", "payments"),
    ("billing_receipt", "receipts"),
    ("billing_reversal", "reversals"),
)

ATTACH = "".join(triggers.attach(table, entity, "id", "organisation_id") for table, entity in TRACKED)
DETACH = "".join(triggers.detach(table) for table, _ in TRACKED)

# Money records: inserted, never changed or deleted, whatever the application code does.
# A mistake is undone by a reversal, as in the ledger.
REFUSE_CHANGE = """
CREATE OR REPLACE FUNCTION billing_refuse_change() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
    RAISE EXCEPTION 'billing records are append-only (% on % refused)', TG_OP, TG_TABLE_NAME
        USING ERRCODE = 'insufficient_privilege';
END;
$$;
"""

APPEND_ONLY = REFUSE_CHANGE + "".join(
    f"""
CREATE TRIGGER {table}_no_update_or_delete
    BEFORE UPDATE OR DELETE ON {table}
    FOR EACH ROW EXECUTE FUNCTION billing_refuse_change();
"""
    for table, _ in TRACKED
)

DROP_APPEND_ONLY = (
    "".join(
        f"DROP TRIGGER IF EXISTS {table}_no_update_or_delete ON {table};\n"
        for table, _ in TRACKED
    )
    + "DROP FUNCTION IF EXISTS billing_refuse_change();\n"
)


class Migration(migrations.Migration):
    dependencies = [
        ("billing", "0001_initial"),
        ("sync", "0003_offline_creation_times"),
    ]

    operations = [
        migrations.RunSQL(ATTACH, reverse_sql=DETACH),
        migrations.RunSQL(APPEND_ONLY, reverse_sql=DROP_APPEND_ONLY),
    ]
