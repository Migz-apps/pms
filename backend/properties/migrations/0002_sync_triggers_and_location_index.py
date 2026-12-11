from django.db import migrations

from sync import triggers

TRACKED = (
    # (table, sync entity)
    ("properties_building", "buildings"),
    ("properties_floor", "floors"),
    ("properties_unit", "units"),
    ("properties_propertyphoto", "property_photos"),
)

ATTACH = "".join(triggers.attach(table, entity, "id", "organisation_id") for table, entity in TRACKED)
DETACH = "".join(triggers.detach(table) for table, _ in TRACKED)

# Map search (step 26) finds buildings by distance with this same expression, so the index
# applies. An index rather than a generated column: the sync trigger would see a generated
# column as changed on every edit.
LOCATION_INDEX = """
CREATE INDEX properties_building_location ON properties_building USING gist (
    (ST_SetSRID(ST_MakePoint(longitude::float8, latitude::float8), 4326)::geography)
) WHERE latitude IS NOT NULL;
"""


class Migration(migrations.Migration):
    dependencies = [
        ("properties", "0001_initial"),
        ("sync", "0002_triggers"),
    ]

    operations = [
        migrations.RunSQL(ATTACH, reverse_sql=DETACH),
        migrations.RunSQL(
            LOCATION_INDEX, reverse_sql="DROP INDEX IF EXISTS properties_building_location;"
        ),
    ]
