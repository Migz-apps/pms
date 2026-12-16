from django import forms
from django.contrib import admin, messages
from django.contrib.admin.helpers import ActionForm
from django.utils import timezone
from rest_framework.exceptions import APIException

from core.api.errors import problem_parts
from tenancies import deposits
from tenancies.deposit_serializers import DepositEntrySerializer
from tenancies.models import DepositEntry


class ReasonActionForm(ActionForm):
    reason = forms.CharField(required=False, max_length=300, label="Reason")


@admin.register(DepositEntry)
class DepositEntryAdmin(admin.ModelAdmin):
    """Read only: entries are never changed or deleted. After the owner's 7 days, only the
    platform team reverses an entry, here, on request and with the reason; the reversal is
    audited and the people involved are told, like one made in the app."""

    list_display = ("entry_date", "kind", "amount", "lease", "organisation", "created_at")
    list_filter = ("kind",)
    search_fields = ("id", "lease__id", "organisation__id")
    action_form = ReasonActionForm
    actions = ("reverse_entries",)

    def has_add_permission(self, request, obj=None):
        return False

    def has_change_permission(self, request, obj=None):
        return False

    def has_delete_permission(self, request, obj=None):
        return False

    def has_reverse_permission(self, request):
        return request.user.is_active and request.user.is_superuser

    @admin.action(
        description="Reverse the selected entries (platform team), giving the reason",
        permissions=("reverse",),
    )
    def reverse_entries(self, request, queryset):
        reason = request.POST.get("reason", "").strip()
        if not reason:
            self.message_user(request, "Give the reason for the reversal.", messages.ERROR)
            return
        for entry in queryset.select_related("organisation"):
            serializer = DepositEntrySerializer(
                data={
                    "lease": str(entry.lease_id),
                    "kind": DepositEntry.Kind.REVERSAL,
                    "amount": entry.amount.as_api(),
                    "entry_date": timezone.localdate().isoformat(),
                    "reason": reason,
                    "reverses": str(entry.pk),
                },
                context={"request": request, "organisation": entry.organisation},
            )
            try:
                serializer.is_valid(raise_exception=True)
                deposits.record(request, None, serializer, by_platform=True)
            except APIException as error:
                _, detail, errors = problem_parts(error)
                problems = "; ".join(str(item.get("detail", "")) for item in errors) or detail
                self.message_user(request, f"{entry}: {problems}", messages.ERROR)
            else:
                self.message_user(request, f"{entry}: reversed.", messages.SUCCESS)
