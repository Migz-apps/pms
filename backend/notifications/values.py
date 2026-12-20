"""What a notification says about a lease, written once for every kind. Never a phone number
or email: the inbox travels to phones and the push text passes through Google."""

PLACE_SEPARATOR = " · "


def place_of(lease):
    """The place as the app writes it: "Building · Unit"."""
    unit = lease.unit
    return f"{unit.building.name}{PLACE_SEPARATOR}{unit.name}"


def about_lease(lease):
    return {
        "lease": str(lease.pk),
        "place": place_of(lease),
        "tenant_name": lease.tenant.full_name,
        "organisation_name": lease.organisation.name,
    }


def label_of(record):
    """A short name for any record, for "your change to … was not saved"."""
    if hasattr(record, "unit") and hasattr(record, "tenant"):
        return place_of(record)
    for name in ("full_name", "name", "number"):
        value = getattr(record, name, None)
        if isinstance(value, str) and value:
            return value
    return ""
