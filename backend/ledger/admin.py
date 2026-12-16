from django.contrib import admin

from ledger.models import Account, LedgerLine, LedgerTransaction


class ReadOnlyAdmin(admin.ModelAdmin):
    """The ledger is read only: the database refuses changes anyway. Money events are
    recorded and reversed through the records that cause them (such as deposit entries)."""

    def has_add_permission(self, request, obj=None):
        return False

    def has_change_permission(self, request, obj=None):
        return False

    def has_delete_permission(self, request, obj=None):
        return False


class LedgerLineInline(admin.TabularInline):
    model = LedgerLine
    fields = (
        "account",
        "amount_hundredths",
        "amount_currency",
        "lease",
        "tenant",
        "unit",
        "building",
    )
    readonly_fields = fields
    extra = 0
    can_delete = False

    def has_add_permission(self, request, obj=None):
        return False


@admin.register(LedgerTransaction)
class LedgerTransactionAdmin(ReadOnlyAdmin):
    list_display = ("occurred_on", "kind", "currency", "organisation", "source_type", "created_at")
    list_filter = ("kind",)
    search_fields = ("id", "source_id", "organisation__id")
    inlines = (LedgerLineInline,)


@admin.register(Account)
class AccountAdmin(ReadOnlyAdmin):
    list_display = ("code", "type", "organisation")
    list_filter = ("code",)
