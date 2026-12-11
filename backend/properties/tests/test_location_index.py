import pytest
from django.db import connection

# The same expression as the index in migration 0002; map search (step 26) uses it too.
DISTANCE_SQL = """
SELECT name, round(ST_Distance(
    ST_SetSRID(ST_MakePoint(longitude::float8, latitude::float8), 4326)::geography,
    ST_SetSRID(ST_MakePoint(%s, %s), 4326)::geography
))
FROM properties_building
WHERE latitude IS NOT NULL
ORDER BY 2
"""


@pytest.mark.django_db
def test_buildings_with_coordinates_are_indexed_for_map_search(landlord, make_building):
    make_building(landlord.organisation, name="CHIC", latitude="-1.941919", longitude="30.058332")
    make_building(
        landlord.organisation, name="Heights", latitude="-1.952708", longitude="30.092776"
    )
    make_building(landlord.organisation, name="No coordinates")

    with connection.cursor() as cursor:
        cursor.execute(
            "SELECT indexdef FROM pg_indexes WHERE indexname = 'properties_building_location'"
        )
        (definition,) = cursor.fetchone()
        cursor.execute(DISTANCE_SQL, [30.0619, -1.9440])
        nearest = cursor.fetchall()

    assert "gist" in definition
    assert [name for name, _metres in nearest] == ["CHIC", "Heights"]
    assert nearest[0][1] < 500
