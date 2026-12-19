from django.contrib import admin

from sync.models import RefusedChange


@admin.register(RefusedChange)
class RefusedChangeAdmin(admin.ModelAdmin):
    """Offline edits the server refused, with what their author typed, for support. Only
    superusers see them: the values may hold personal details. Read only; erased after 50
    days (purge_idempotency_keys)."""

    list_display = ("created_at", "entity", "record_id", "author")
    list_select_related = ("event", "author")
    fields = ("created_at", "entity", "record_id", "refused_fields", "author", "values")
    readonly_fields = fields
    ordering = ("-created_at",)

    @admin.display(description="Record type")
    def entity(self, refused):
        return refused.event.entity

    @admin.display(description="Record")
    def record_id(self, refused):
        return refused.event.record_id

    @admin.display(description="Refused fields")
    def refused_fields(self, refused):
        return ", ".join(refused.event.fields)

    def has_module_permission(self, request):
        return request.user.is_superuser

    def has_view_permission(self, request, obj=None):
        return request.user.is_superuser

    def has_add_permission(self, request, obj=None):
        return False

    def has_change_permission(self, request, obj=None):
        return False

    def has_delete_permission(self, request, obj=None):
        return False
