from django.contrib import admin

from organisations.admin import ViewOnlyAdminMixin
from tasks.models import Task, TaskUpdate


class TaskUpdateInline(ViewOnlyAdminMixin, admin.TabularInline):
    model = TaskUpdate
    extra = 0
    fields = ("created_at", "kind", "by", "note", "assignee")


@admin.register(Task)
class TaskAdmin(ViewOnlyAdminMixin, admin.ModelAdmin):
    """For support: tasks change through the app, where the rules apply and are audited."""

    list_display = ("title", "organisation", "status", "due_on", "created_at")
    list_filter = ("status",)
    search_fields = ("title", "building__name", "organisation__name")
    inlines = (TaskUpdateInline,)
