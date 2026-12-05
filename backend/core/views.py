from django.db import DatabaseError, connection
from rest_framework import status
from rest_framework.decorators import api_view, authentication_classes, permission_classes
from rest_framework.permissions import AllowAny
from rest_framework.response import Response

POSTGIS_INSTALLED_SQL = "SELECT EXISTS (SELECT 1 FROM pg_extension WHERE extname = 'postgis')"


@api_view(["GET"])
@authentication_classes([])
@permission_classes([AllowAny])
def health(request):
    """Report whether the API, the database and PostGIS are usable.

    Deliberately returns no version numbers so it reveals nothing useful to attackers.
    """
    try:
        with connection.cursor() as cursor:
            cursor.execute(POSTGIS_INSTALLED_SQL)
            postgis = bool(cursor.fetchone()[0])
    except DatabaseError:
        return Response(
            {"status": "error", "database": "unavailable", "postgis": False},
            status=status.HTTP_503_SERVICE_UNAVAILABLE,
        )
    return Response(
        {"status": "ok" if postgis else "degraded", "database": "ok", "postgis": postgis}
    )
