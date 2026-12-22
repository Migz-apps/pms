from django.contrib import admin

from maintenance.models import RepairRequest, RepairUpdate
from organisations.admin import ViewOnlyAdminMixin


class RepairUpdateInline(ViewOnlyAdminMixin, admin.TabularInline):
    model = RepairUpdate
    extra = 0
    fields = ("created_at", "kind", "by", "note", "assignee", "worker_name", "rating")


@admin.register(RepairRequest)
class RepairRequestAdmin(ViewOnlyAdminMixin, admin.ModelAdmin):
    """For support: repairs change through the app, where the rules apply and are audited.
    The outside worker's phone number is left out."""

    list_display = ("__str__", "organisation", "urgency", "status", "created_at")
    list_filter = ("status", "urgency", "category")
    search_fields = ("building__name", "unit__name", "organisation__name")
    exclude = ("worker_phone",)
    inlines = (RepairUpdateInline,)
