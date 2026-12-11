"""Kinds of units and the fields each one has. The app keeps the same table
(app/lib/data/models/unit.dart): change both together."""

from django.db import models


class UnitType(models.TextChoices):
    APARTMENT = "apartment", "Apartment"
    HOUSE = "house", "House"
    ROOM = "room", "Room"
    OFFICE = "office", "Office"
    SHOP = "shop", "Shop"
    MARKET_STALL = "market_stall", "Market stall"
    WAREHOUSE = "warehouse", "Warehouse"
    PARKING_SPACE = "parking_space", "Parking space"


class Category(models.TextChoices):
    RESIDENTIAL = "residential", "Residential"
    COMMERCIAL = "commercial", "Commercial"
    EITHER = "either", "Residential or commercial"


CATEGORIES = {
    UnitType.APARTMENT: Category.RESIDENTIAL,
    UnitType.HOUSE: Category.RESIDENTIAL,
    UnitType.ROOM: Category.RESIDENTIAL,
    UnitType.OFFICE: Category.COMMERCIAL,
    UnitType.SHOP: Category.COMMERCIAL,
    UnitType.MARKET_STALL: Category.COMMERCIAL,
    UnitType.WAREHOUSE: Category.COMMERCIAL,
    UnitType.PARKING_SPACE: Category.EITHER,
}

# Fields only some types have. Every type has a name, a floor, a size and notes.
TYPE_FIELDS = ("bedrooms", "bathrooms", "furnished", "private_bathroom", "street_facing", "covered")

FIELDS_BY_TYPE = {
    UnitType.APARTMENT: frozenset({"bedrooms", "bathrooms", "furnished"}),
    UnitType.HOUSE: frozenset({"bedrooms", "bathrooms", "furnished"}),
    UnitType.ROOM: frozenset({"furnished", "private_bathroom"}),
    UnitType.OFFICE: frozenset(),
    UnitType.SHOP: frozenset({"street_facing"}),
    UnitType.MARKET_STALL: frozenset(),
    UnitType.WAREHOUSE: frozenset(),
    UnitType.PARKING_SPACE: frozenset({"covered"}),
}

# Commercial space is let by its size.
REQUIRED_BY_TYPE = {
    UnitType.OFFICE: frozenset({"size_m2"}),
    UnitType.WAREHOUSE: frozenset({"size_m2"}),
}


def fields_not_used_by(unit_type):
    """Type fields that must stay empty for this type (cleared when the type changes)."""
    return [name for name in TYPE_FIELDS if name not in FIELDS_BY_TYPE[unit_type]]


def required_by(unit_type):
    return REQUIRED_BY_TYPE.get(unit_type, frozenset())
