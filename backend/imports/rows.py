"""One import row from start to end: the records it names or makes, in order, with every
problem collected so the landlord sees them all at once."""

from core.api.errors import flatten_errors
from imports.money import balance_for, check_balance, deposit_for
from imports.serializers import RowLinksSerializer
from imports.stages import RowProblem, building_for, lease_for, tenant_for, unit_for


def _collect(result, stage, *args):
    """Runs one stage; its problems are added to the row's. None when it failed."""
    try:
        return stage(*args)
    except RowProblem as problem:
        result["errors"] += problem.errors
        if problem.existing_tenant is not None:
            result["existing_tenant"] = problem.existing_tenant
        return None


def import_row(run, index, row):
    """Makes one row's records; returns what was found or made, and every problem."""
    result = {
        "row": index + 1,
        "building": None,
        "unit": None,
        "tenant": None,
        "same_as_row": None,
        "existing_tenant": None,
        "errors": [],
    }
    links = RowLinksSerializer(
        data={
            "row": row.get("row") or index + 1,
            "building": row.get("building"),
            "tenant": row.get("tenant"),
        },
        context=run.context(),
    )
    if not links.is_valid():
        result["errors"] = flatten_errors(links.errors)
        return result
    result["row"] = links.validated_data["row"]
    row = {**row, "row": result["row"]}

    unit = tenant = None
    building = _collect(result, building_for, run, row, links.validated_data.get("building"))
    if building is not None:
        building, result["building"] = building
        found = _collect(result, unit_for, run, row, building)
        if found is not None:
            unit, result["unit"] = found
    person = _collect(result, tenant_for, run, row, links.validated_data.get("tenant"))
    if person is not None:
        tenant, result["tenant"], result["same_as_row"] = person
    lease = _collect(result, lease_for, run, row, unit, tenant)
    if lease is None:
        _collect(result, check_balance, run, row)
    else:
        _collect(result, deposit_for, run, row, lease)
        _collect(result, balance_for, run, row, lease)
    return result
