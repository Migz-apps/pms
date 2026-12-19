"""Bulk onboarding: buildings, units, tenants, leases, deposits received and what tenants
owed before, made from a reviewed document in one transaction. Online only, so nothing has
to be merged on a phone afterwards: the records reach phones through the usual sync."""

from django.db import connection, transaction
from rest_framework.exceptions import PermissionDenied

from audit import actions
from audit.services import record
from imports.rows import import_row
from imports.stages import ImportRun
from notifications.services import muted
from organisations.permissions import MANAGERS_ONLY
from organisations.roles import Permission

# An import makes places, tenants, leases and money records: owners and managers.
IMPORT_PERMISSIONS = (
    Permission.MANAGE_PROPERTIES,
    Permission.MANAGE_TENANTS,
    Permission.VIEW_LEASES,
    Permission.RECORD_MONEY,
)
COUNTED = ("buildings", "units", "tenants", "leases", "deposits", "opening_balances")


def can_import(membership):
    return all(membership.can(permission) for permission in IMPORT_PERMISSIONS)


def require_importer(actor):
    if not can_import(actor):
        raise PermissionDenied(MANAGERS_ONLY, code="role_not_allowed")


def _check_as_at_commit():
    """Run the checks the database keeps for the commit, so a check reports them too."""
    with connection.cursor() as cursor:
        cursor.execute("SET CONSTRAINTS ALL IMMEDIATE")


def run_import(request, actor, rows, *, commit):
    """Makes every row's records in one transaction; returns (results, counts, valid).

    Unless `commit` is set and every row is valid, the transaction is rolled back: a check
    runs the very same import, so what it reports is what saving does.
    """
    require_importer(actor)
    run = ImportRun(request=request, actor=actor)
    # One import makes hundreds of records: nobody is notified of each.
    with transaction.atomic(), muted():
        results = [import_row(run, index, row) for index, row in enumerate(rows)]
        valid = not any(result["errors"] for result in results)
        if valid and commit:
            _audit(run)
        else:
            if valid:
                _check_as_at_commit()
            transaction.set_rollback(True)
    return results, {name: run.counts[name] for name in COUNTED}, valid


def _audit(run):
    """One event for the import as a whole; each record made has its own event too."""
    record(
        actions.TENANTS_IMPORTED,
        target=run.organisation,
        organisation=run.organisation,
        request=run.request,
        changes={name: [None, run.counts[name]] for name in COUNTED},
    )
