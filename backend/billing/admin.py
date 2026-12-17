from django.contrib import admin, messages
from rest_framework.exceptions import APIException

from billing import reversals
from billing.models import Invoice, Payment, Receipt, Reversal
from billing.serializers import ReversalSerializer
from core.api.errors import problem_parts
from tenancies.admin import ReasonActionForm


class ReadOnlyAdmin(admin.ModelAdmin):
    """Billing records are never changed or deleted (the database refuses it anyway)."""

    def has_add_permission(self, request, obj=None):
        return False

    def has_change_permission(self, request, obj=None):
        return False

    def has_delete_permission(self, request, obj=None):
        return False


class ReversibleAdmin(ReadOnlyAdmin):
    """After the owner's 7 days, only the platform team reverses an invoice or a payment,
    here, on request and with the reason; audited and told like one made in the app."""

    action_form = ReasonActionForm
    actions = ("reverse_records",)
    target = ""

    def has_reverse_permission(self, request):
        return request.user.is_active and request.user.is_superuser

    @admin.action(
        description="Reverse the selected records (platform team), giving the reason",
        permissions=("reverse",),
    )
    def reverse_records(self, request, queryset):
        reason = request.POST.get("reason", "").strip()
        if not reason:
            self.message_user(request, "Give the reason for the reversal.", messages.ERROR)
            return
        for record in queryset.select_related("organisation__country"):
            serializer = ReversalSerializer(
                data={self.target: str(record.pk), "reason": reason},
                context={"request": request, "organisation": record.organisation},
            )
            try:
                serializer.is_valid(raise_exception=True)
                reversals.reverse(request, None, serializer, by_platform=True)
            except APIException as error:
                _, detail, errors = problem_parts(error)
                problems = "; ".join(str(item.get("detail", "")) for item in errors) or detail
                self.message_user(request, f"{record}: {problems}", messages.ERROR)
            else:
                self.message_user(request, f"{record}: reversed.", messages.SUCCESS)


@admin.register(Invoice)
class InvoiceAdmin(ReversibleAdmin):
    target = "invoice"
    list_display = ("number", "kind", "amount", "due_date", "lease", "organisation")
    list_filter = ("kind",)
    search_fields = ("id", "number", "lease__id", "organisation__id")


@admin.register(Payment)
class PaymentAdmin(ReversibleAdmin):
    target = "payment"
    list_display = ("paid_on", "method", "amount", "lease", "organisation", "created_at")
    list_filter = ("method", "channel")
    search_fields = ("id", "reference", "lease__id", "organisation__id")


@admin.register(Receipt)
class ReceiptAdmin(ReadOnlyAdmin):
    list_display = ("number", "issued_on", "payment", "organisation")
    search_fields = ("id", "number", "organisation__id")


@admin.register(Reversal)
class ReversalAdmin(ReadOnlyAdmin):
    list_display = ("reversed_on", "invoice", "payment", "organisation")
    search_fields = ("id", "invoice__number", "organisation__id")
