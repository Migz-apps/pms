import pytest

from monitoring import health


def test_server_health_gives_what_the_system_offers():
    reading = health.server_health()

    assert reading["disk"]["total_bytes"] > reading["disk"]["free_bytes"] > 0
    # Windows has no /proc and no load average: those readings are then None.
    assert reading["memory"] is None or reading["memory"]["total_bytes"] > 0
    assert reading["load"] is None or len(reading["load"]) == 3
    assert reading["uptime_seconds"] is None or reading["uptime_seconds"] > 0


@pytest.mark.django_db
def test_the_database_reports_its_size_and_largest_tables():
    reading = health.database()

    assert reading["size_bytes"] > 0
    assert reading["connections"] >= 1
    assert 0 < len(reading["largest_tables"]) <= health.LARGEST_TABLES
    sizes = [table["size_bytes"] for table in reading["largest_tables"]]
    assert sizes == sorted(sizes, reverse=True)
