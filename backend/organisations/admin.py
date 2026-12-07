from django.contrib import admin

from organisations.models import Membership, Organisation


class ViewOnlyAdminMixin:
    """Changes go through the API, where the member rules apply and every change is audited."""

    def has_add_permission(self, request, obj=None):
        return False

    def has_change_permission(self, request, obj=None):
        return False

    def has_delete_permission(self, request, obj=None):
        return False


class MembershipInline(ViewOnlyAdminMixin, admin.TabularInline):
    model = Membership
    extra = 0


@admin.register(Organisation)
class OrganisationAdmin(ViewOnlyAdminMixin, admin.ModelAdmin):
    list_display = ("name", "country", "created_at")
    list_filter = ("country",)
    search_fields = ("name",)
    inlines = (MembershipInline,)


@admin.register(Membership)
class MembershipAdmin(ViewOnlyAdminMixin, admin.ModelAdmin):
    list_display = ("user", "organisation", "role", "created_at")
    list_filter = ("role",)
    search_fields = ("user__phone", "user__email", "organisation__name")
