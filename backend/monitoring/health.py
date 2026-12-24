"""Server health, read from the operating system and PostgreSQL when the console asks: no agent
and no extra package. A reading the system does not offer (Windows has no load average and no
/proc) is None."""

import os
import shutil
from pathlib import Path

from django.conf import settings
from django.db import connection

PROC = Path("/proc")
KILOBYTE = 1024
LARGEST_TABLES = 8

DATABASE_FIGURES = """
SELECT pg_database_size(current_database()),
       (SELECT count(*) FROM pg_stat_activity WHERE datname = current_database())
"""
LARGEST_TABLES_SQL = """
SELECT relname, pg_total_relation_size(relid)
FROM pg_stat_user_tables
ORDER BY 2 DESC, 1
LIMIT %s
"""


def server_health():
    return {
        "disk": disk(),
        "memory": memory(),
        "load": load(),
        "uptime_seconds": uptime_seconds(),
    }


def disk():
    """Space on the disk holding uploaded files (MEDIA_ROOT, or the nearest folder above it
    that exists)."""
    path = Path(settings.MEDIA_ROOT)
    while not path.exists() and path != path.parent:
        path = path.parent
    usage = shutil.disk_usage(path)
    return {"total_bytes": usage.total, "free_bytes": usage.free}


def memory():
    meminfo = PROC / "meminfo"
    if not meminfo.exists():
        return None
    values = {}
    for line in meminfo.read_text().splitlines():
        name, _, rest = line.partition(":")
        values[name] = int(rest.split()[0]) * KILOBYTE
    return {"total_bytes": values["MemTotal"], "available_bytes": values["MemAvailable"]}


def load():
    if not hasattr(os, "getloadavg"):
        return None
    return [round(value, 2) for value in os.getloadavg()]


def uptime_seconds():
    uptime = PROC / "uptime"
    if not uptime.exists():
        return None
    return int(float(uptime.read_text().split()[0]))


def database():
    """The database's size, its open connections and its largest tables."""
    with connection.cursor() as cursor:
        cursor.execute(DATABASE_FIGURES)
        size, connections = cursor.fetchone()
        cursor.execute(LARGEST_TABLES_SQL, [LARGEST_TABLES])
        tables = [{"name": name, "size_bytes": size} for name, size in cursor.fetchall()]
    return {"size_bytes": size, "connections": connections, "largest_tables": tables}
