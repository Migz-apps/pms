from django.contrib import admin, messages
from rest_framework.exceptions import APIException

from billing.admin import ReadOnlyAdmin
from core.api.errors import problem_parts
from expenses import services
from expenses.models import Expense
from expenses.serializers import ExpenseReversalSerializer
from tenancies.admin import ReasonActionForm


@admin.register(Expense)
class ExpenseAdmin(ReadOnlyAdmin):
    """Read only: expenses are never changed or deleted. After the owner's 7 days, only the
    platform team reverses one, here, on request and with the reason; audited and told like
    one made in the app."""

    list_display = ("paid_on", "category", "amount", "building", "repair", "organisation")
    list_filter = ("category", "method")
    search_fields = ("id", "repair__id", "building__name", "organisation__id")
    action_form = ReasonActionForm
    actions = ("reverse_expenses",)

    def has_reverse_permission(self, request):
        return request.user.is_active and request.user.is_superuser

    @admin.action(
        description="Reverse the selected expenses (platform team), giving the reason",
        permissions=("reverse",),
    )
    def reverse_expenses(self, request, queryset):
        reason = request.POST.get("reason", "").strip()
        if not reason:
            self.message_user(request, "Give the reason for the reversal.", messages.ERROR)
            return
        for expense in queryset.select_related("organisation__country"):
            serializer = ExpenseReversalSerializer(
                data={"reverses": str(expense.pk), "reason": reason},
                context={"request": request, "organisation": expense.organisation},
            )
            try:
                serializer.is_valid(raise_exception=True)
                services.reverse(request, None, serializer, by_platform=True)
            except APIException as error:
                _, detail, errors = problem_parts(error)
                problems = "; ".join(str(item.get("detail", "")) for item in errors) or detail
                self.message_user(request, f"{expense}: {problems}", messages.ERROR)
            else:
                self.message_user(request, f"{expense}: reversed.", messages.SUCCESS)
