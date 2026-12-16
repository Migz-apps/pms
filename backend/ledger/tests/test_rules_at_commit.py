"""The ledger's commit-time rules, checked with real commits.

Other tests run inside one transaction that never commits. These use a second connection
that commits, then empties what it wrote with the setting only tests use.
"""

import psycopg
import pytest
from django.db import connection

PARAMETERS = ("dbname", "user", "password", "host", "port")


def other_connection():
    params = connection.get_connection_params()
    return psycopg.connect(**{key: params[key] for key in PARAMETERS if key in params})


def insert(cursor, sql, *values):
    cursor.execute(sql, values)
    return cursor.fetchone()[0] if cursor.description else None


def new_transaction(cursor, organisation_id):
    return insert(
        cursor,
        "INSERT INTO ledger_ledgertransaction (organisation_id, occurred_on, kind, currency,"
        " source_type, source_id, created_at, updated_at) VALUES"
        " (%s, '2027-01-05', 'deposit_received', 'RWF', 'tests.source', gen_random_uuid(),"
        " now(), now()) RETURNING id",
        organisation_id,
    )


def new_line(cursor, transaction_id, account_id, hundredths):
    insert(
        cursor,
        "INSERT INTO ledger_ledgerline (transaction_id, account_id, amount_hundredths,"
        " amount_currency, created_at, updated_at) VALUES (%s, %s, %s, 'RWF', now(), now())",
        transaction_id,
        account_id,
        hundredths,
    )


@pytest.fixture
def committed_organisation(db):
    """An organisation with two accounts and one balanced transaction, committed."""
    with other_connection() as setup, setup.cursor() as cursor:
        organisation_id = insert(
            cursor,
            "INSERT INTO organisations_organisation (name, country_id, created_at, updated_at)"
            " VALUES ('Commit test', 'RW', now(), now()) RETURNING id",
        )
        accounts = [
            insert(
                cursor,
                "INSERT INTO ledger_account (organisation_id, code, type, created_at,"
                " updated_at) VALUES (%s, %s, %s, now(), now()) RETURNING id",
                organisation_id,
                code,
                kind,
            )
            for code, kind in (("money_received", "asset"), ("deposits_held", "liability"))
        ]
        posted = new_transaction(cursor, organisation_id)
        new_line(cursor, posted, accounts[0], 500)
        new_line(cursor, posted, accounts[1], -500)
    try:
        yield organisation_id, accounts, posted
    finally:
        with other_connection() as cleanup, cleanup.cursor() as cursor:
            cursor.execute("SET LOCAL pms.allow_ledger_truncate = 'on'")
            cursor.execute("TRUNCATE ledger_ledgerline, ledger_ledgertransaction, ledger_account")
            cursor.execute(
                "DELETE FROM organisations_organisation WHERE id = %s", [organisation_id]
            )
            cursor.execute(
                "DELETE FROM sync_synctombstone WHERE record_id = %s", [str(organisation_id)]
            )


def test_an_unbalanced_transaction_cannot_be_committed(committed_organisation):
    organisation_id, accounts, _ = committed_organisation

    with other_connection() as session:
        with session.cursor() as cursor:
            posted = new_transaction(cursor, organisation_id)
            new_line(cursor, posted, accounts[0], 500)
            new_line(cursor, posted, accounts[1], -400)
        with pytest.raises(psycopg.errors.CheckViolation, match="does not balance"):
            session.commit()


def test_no_line_joins_a_committed_transaction(committed_organisation):
    _, accounts, posted = committed_organisation

    with other_connection() as session, session.cursor() as cursor:
        with pytest.raises(psycopg.errors.CheckViolation, match="only together"):
            new_line(cursor, posted, accounts[0], 100)
        session.rollback()
