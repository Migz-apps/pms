"""Audit events for buildings, floors, units and their photos."""

from audit import actions
from audit.services import changes_between, record
from properties.models import Building, Floor, PropertyPhoto, Unit

ACTIONS = {
    Building: (actions.BUILDING_CREATED, actions.BUILDING_UPDATED, actions.BUILDING_DELETED),
    Floor: (actions.FLOOR_CREATED, actions.FLOOR_UPDATED, actions.FLOOR_DELETED),
    Unit: (actions.UNIT_CREATED, actions.UNIT_UPDATED, actions.UNIT_DELETED),
    PropertyPhoto: (actions.PROPERTY_PHOTO_ADDED, None, actions.PROPERTY_PHOTO_DELETED),
}


def _text(value):
    return None if value is None else str(value)


def snapshot(instance):
    """The audited fields of a record, as JSON-ready values."""
    if isinstance(instance, Building):
        return {
            "name": instance.name,
            "address": instance.address,
            "landmark": instance.landmark,
            "latitude": _text(instance.latitude),
            "longitude": _text(instance.longitude),
            "archived": instance.archived_at is not None,
        }
    if isinstance(instance, Floor):
        return {
            "building": _text(instance.building_id),
            "name": instance.name,
            "level": instance.level,
        }
    if isinstance(instance, Unit):
        return {
            "building": _text(instance.building_id),
            "floor": _text(instance.floor_id),
            "name": instance.name,
            "unit_type": instance.unit_type,
            "size_m2": _text(instance.size_m2),
            "bedrooms": instance.bedrooms,
            "bathrooms": instance.bathrooms,
            "furnished": instance.furnished,
            "private_bathroom": instance.private_bathroom,
            "street_facing": instance.street_facing,
            "covered": instance.covered,
            "notes": instance.notes,
            "archived": instance.archived_at is not None,
        }
    return {"building": _text(instance.building_id), "unit": _text(instance.unit_id)}


def _record(action, request, instance, changes):
    record(
        action,
        target=instance,
        organisation=instance.organisation,
        request=request,
        changes=changes,
    )


def created(request, instance):
    _record(ACTIONS[type(instance)][0], request, instance, changes_between({}, snapshot(instance)))


def updated(request, instance, before):
    """Returns the changes recorded ({} when nothing changed)."""
    changes = changes_between(before, snapshot(instance))
    if changes:
        _record(ACTIONS[type(instance)][1], request, instance, changes)
    return changes


def deleted(request, instance):
    """Call before deleting: the record's ID is cleared once it is gone."""
    _record(ACTIONS[type(instance)][2], request, instance, changes_between(snapshot(instance), {}))
