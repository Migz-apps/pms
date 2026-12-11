from django.contrib import admin

from organisations.admin import ViewOnlyAdminMixin
from properties.models import Building, Floor, Unit


class FloorInline(ViewOnlyAdminMixin, admin.TabularInline):
    model = Floor
    extra = 0
    exclude = ("organisation",)


class UnitInline(ViewOnlyAdminMixin, admin.TabularInline):
    model = Unit
    extra = 0
    fields = ("name", "unit_type", "floor", "size_m2", "archived_at")


@admin.register(Building)
class BuildingAdmin(ViewOnlyAdminMixin, admin.ModelAdmin):
    """For support: changes go through the app, where the rules apply and are audited."""

    list_display = ("name", "organisation", "address", "archived_at", "created_at")
    list_filter = ("organisation__country",)
    search_fields = ("name", "address", "organisation__name")
    inlines = (FloorInline, UnitInline)
