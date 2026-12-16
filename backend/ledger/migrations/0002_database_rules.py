from django.db import migrations

# The ledger's rules, enforced by the database whatever the application code does.
# Rule breaks raise check_violation (an integrity error); changes raise
# insufficient_privilege, like the audit log.
CREATE_RULES = """
-- A transaction records the database transaction writing it. A reversal undoes a
-- transaction of the same organisation and currency that is not itself a reversal.
CREATE OR REPLACE FUNCTION ledger_check_transaction() RETURNS trigger
LANGUAGE plpgsql AS $$
DECLARE
    reversed record;
BEGIN
    NEW.db_transaction := pg_current_xact_id()::text::bigint;
    IF NEW.reverses_id IS NOT NULL THEN
        SELECT organisation_id, kind, currency INTO reversed
        FROM ledger_ledgertransaction WHERE id = NEW.reverses_id;
        IF reversed.kind = 'reversal' THEN
            RAISE EXCEPTION 'a ledger reversal cannot be reversed'
                USING ERRCODE = 'check_violation';
        END IF;
        IF reversed.organisation_id <> NEW.organisation_id
           OR reversed.currency <> NEW.currency THEN
            RAISE EXCEPTION 'a ledger reversal keeps the organisation and currency it reverses'
                USING ERRCODE = 'check_violation';
        END IF;
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER ledger_transaction_check
    BEFORE INSERT ON ledger_ledgertransaction
    FOR EACH ROW EXECUTE FUNCTION ledger_check_transaction();

-- A line joins its transaction only while that transaction is being written, in its
-- currency, on an account of its organisation.
CREATE OR REPLACE FUNCTION ledger_check_line() RETURNS trigger
LANGUAGE plpgsql AS $$
DECLARE
    header record;
BEGIN
    SELECT organisation_id, currency, db_transaction INTO header
    FROM ledger_ledgertransaction WHERE id = NEW.transaction_id;
    IF header.db_transaction IS DISTINCT FROM pg_current_xact_id()::text::bigint THEN
        RAISE EXCEPTION 'ledger lines are added only together with their transaction'
            USING ERRCODE = 'check_violation';
    END IF;
    IF NEW.amount_currency <> header.currency THEN
        RAISE EXCEPTION 'a ledger line is in the currency of its transaction'
            USING ERRCODE = 'check_violation';
    END IF;
    IF NOT EXISTS (
        SELECT 1 FROM ledger_account
        WHERE id = NEW.account_id AND organisation_id = header.organisation_id
    ) THEN
        RAISE EXCEPTION 'a ledger line uses an account of its organisation'
            USING ERRCODE = 'check_violation';
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER ledger_line_check
    BEFORE INSERT ON ledger_ledgerline
    FOR EACH ROW EXECUTE FUNCTION ledger_check_line();

-- Checked when the database transaction commits, once every line is in: at least two
-- lines, debits equal credits, and a reversal is the exact opposite of what it reverses.
CREATE OR REPLACE FUNCTION ledger_check_complete() RETURNS trigger
LANGUAGE plpgsql AS $$
DECLARE
    line_count bigint;
    total numeric;
BEGIN
    SELECT count(*), coalesce(sum(amount_hundredths), 0) INTO line_count, total
    FROM ledger_ledgerline WHERE transaction_id = NEW.id;
    IF line_count < 2 THEN
        RAISE EXCEPTION 'ledger transaction % needs at least two lines', NEW.id
            USING ERRCODE = 'check_violation';
    END IF;
    IF total <> 0 THEN
        RAISE EXCEPTION 'ledger transaction % does not balance', NEW.id
            USING ERRCODE = 'check_violation';
    END IF;
    IF NEW.reverses_id IS NOT NULL AND EXISTS (
        (
            SELECT account_id, -amount_hundredths, lease_id, tenant_id, unit_id, building_id
            FROM ledger_ledgerline WHERE transaction_id = NEW.reverses_id
            EXCEPT ALL
            SELECT account_id, amount_hundredths, lease_id, tenant_id, unit_id, building_id
            FROM ledger_ledgerline WHERE transaction_id = NEW.id
        )
        UNION ALL
        (
            SELECT account_id, amount_hundredths, lease_id, tenant_id, unit_id, building_id
            FROM ledger_ledgerline WHERE transaction_id = NEW.id
            EXCEPT ALL
            SELECT account_id, -amount_hundredths, lease_id, tenant_id, unit_id, building_id
            FROM ledger_ledgerline WHERE transaction_id = NEW.reverses_id
        )
    ) THEN
        RAISE EXCEPTION 'ledger reversal % is not the exact opposite of what it reverses', NEW.id
            USING ERRCODE = 'check_violation';
    END IF;
    RETURN NULL;
END;
$$;

CREATE CONSTRAINT TRIGGER ledger_transaction_complete
    AFTER INSERT ON ledger_ledgertransaction
    DEFERRABLE INITIALLY DEFERRED
    FOR EACH ROW EXECUTE FUNCTION ledger_check_complete();

-- Rows are inserted, never changed or deleted. Emptying a table is refused too, except in
-- sessions that set pms.allow_ledger_truncate (only tests that need it).
CREATE OR REPLACE FUNCTION ledger_refuse_change() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
    IF TG_OP = 'TRUNCATE'
       AND coalesce(current_setting('pms.allow_ledger_truncate', true), '') = 'on' THEN
        RETURN NULL;
    END IF;
    RAISE EXCEPTION 'the ledger is append-only (% refused)', TG_OP
        USING ERRCODE = 'insufficient_privilege';
END;
$$;

CREATE TRIGGER ledger_account_no_update_or_delete
    BEFORE UPDATE OR DELETE ON ledger_account
    FOR EACH ROW EXECUTE FUNCTION ledger_refuse_change();
CREATE TRIGGER ledger_transaction_no_update_or_delete
    BEFORE UPDATE OR DELETE ON ledger_ledgertransaction
    FOR EACH ROW EXECUTE FUNCTION ledger_refuse_change();
CREATE TRIGGER ledger_line_no_update_or_delete
    BEFORE UPDATE OR DELETE ON ledger_ledgerline
    FOR EACH ROW EXECUTE FUNCTION ledger_refuse_change();
CREATE TRIGGER ledger_account_no_truncate
    BEFORE TRUNCATE ON ledger_account
    FOR EACH STATEMENT EXECUTE FUNCTION ledger_refuse_change();
CREATE TRIGGER ledger_transaction_no_truncate
    BEFORE TRUNCATE ON ledger_ledgertransaction
    FOR EACH STATEMENT EXECUTE FUNCTION ledger_refuse_change();
CREATE TRIGGER ledger_line_no_truncate
    BEFORE TRUNCATE ON ledger_ledgerline
    FOR EACH STATEMENT EXECUTE FUNCTION ledger_refuse_change();
"""

DROP_RULES = """
DROP TRIGGER IF EXISTS ledger_line_no_truncate ON ledger_ledgerline;
DROP TRIGGER IF EXISTS ledger_transaction_no_truncate ON ledger_ledgertransaction;
DROP TRIGGER IF EXISTS ledger_account_no_truncate ON ledger_account;
DROP TRIGGER IF EXISTS ledger_line_no_update_or_delete ON ledger_ledgerline;
DROP TRIGGER IF EXISTS ledger_transaction_no_update_or_delete ON ledger_ledgertransaction;
DROP TRIGGER IF EXISTS ledger_account_no_update_or_delete ON ledger_account;
DROP FUNCTION IF EXISTS ledger_refuse_change();
DROP TRIGGER IF EXISTS ledger_transaction_complete ON ledger_ledgertransaction;
DROP FUNCTION IF EXISTS ledger_check_complete();
DROP TRIGGER IF EXISTS ledger_line_check ON ledger_ledgerline;
DROP FUNCTION IF EXISTS ledger_check_line();
DROP TRIGGER IF EXISTS ledger_transaction_check ON ledger_ledgertransaction;
DROP FUNCTION IF EXISTS ledger_check_transaction();
"""


class Migration(migrations.Migration):
    dependencies = [("ledger", "0001_initial")]

    operations = [migrations.RunSQL(CREATE_RULES, reverse_sql=DROP_RULES)]
