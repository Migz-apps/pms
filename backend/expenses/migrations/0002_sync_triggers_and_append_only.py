from django.db import migrations

from sync import triggers

ATTACH = triggers.attach("expenses_expense", "expenses", "id", "organisation_id")
DETACH = triggers.detach("expenses_expense")

# Money records: inserted, never changed or deleted, whatever the application code does.
# A mistake is undone by a reversal, as in the ledger.
APPEND_ONLY = """
CREATE OR REPLACE FUNCTION expenses_refuse_change() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
    RAISE EXCEPTION 'expenses are append-only (% on % refused)', TG_OP, TG_TABLE_NAME
        USING ERRCODE = 'insufficient_privilege';
END;
$$;
CREATE TRIGGER expenses_expense_no_update_or_delete
    BEFORE UPDATE OR DELETE ON expenses_expense
    FOR EACH ROW EXECUTE FUNCTION expenses_refuse_change();
"""

DROP_APPEND_ONLY = """
DROP TRIGGER IF EXISTS expenses_expense_no_update_or_delete ON expenses_expense;
DROP FUNCTION IF EXISTS expenses_refuse_change();
"""


class Migration(migrations.Migration):
    dependencies = [
        ("expenses", "0001_initial"),
        ("sync", "0003_offline_creation_times"),
    ]

    operations = [
        migrations.RunSQL(ATTACH, reverse_sql=DETACH),
        migrations.RunSQL(APPEND_ONLY, reverse_sql=DROP_APPEND_ONLY),
    ]
