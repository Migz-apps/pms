from django.db import models

from core.db import UUIDv7


class BaseModel(models.Model):
    """Fields shared by the platform's records (reference data such as countries is keyed
    by its standard code instead).

    IDs are always assigned by the database, never taken from clients: records created
    offline in the app get their real ID when they reach the server.
    """

    id = models.UUIDField(primary_key=True, db_default=UUIDv7(), editable=False)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        abstract = True
