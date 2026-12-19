"""What the app sends for an import: rows read from a spreadsheet or photographed register
and reviewed by the landlord. Each row's values are in the API's usual formats (dates as
YYYY-MM-DD, amounts as {"amount", "currency"}); the serializers of the records it creates
check them, so an import follows exactly the rules of adding the same records by hand."""

from rest_framework import serializers

from properties.models import Building
from properties.serializers import OrganisationRecordsMixin
from tenancies.models import Tenant

# Rows per import: one transaction, checked in full each time the landlord checks again.
# Each row makes its records through the usual services (about 0.1 s a row), so a request
# stays well within the server's timeout; larger registers are imported in parts.
MAX_IMPORT_ROWS = 100


class ImportSerializer(serializers.Serializer):
    rows = serializers.ListField(
        child=serializers.DictField(), min_length=1, max_length=MAX_IMPORT_ROWS
    )


class RowLinksSerializer(OrganisationRecordsMixin, serializers.Serializer):
    """A row's number in the document, and the existing records the landlord chose for it:
    a building (instead of finding one by name) and a tenant to link the row to."""

    row = serializers.IntegerField(min_value=1)
    building = serializers.PrimaryKeyRelatedField(
        queryset=Building.objects.all(), required=False, allow_null=True
    )
    tenant = serializers.PrimaryKeyRelatedField(
        queryset=Tenant.objects.all(), required=False, allow_null=True
    )

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self.limit_to_organisation("building", "tenant")
