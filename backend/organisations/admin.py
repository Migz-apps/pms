from django import forms
from django.contrib import admin, messages
from rest_framework.exceptions import ValidationError

from accounts.admin import PhoneInputMixin, phone_input_field
from accounts.models import User
from organisations import landlords
from organisations.models import LandlordApplication, Membership, Organisation, TenantRequest

Status = LandlordApplication.Status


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
    # Phones and emails are encrypted and cannot be searched here; find the person in Users.
    search_fields = ("user__full_name", "organisation__name")


class LandlordApplicationForm(forms.ModelForm):
    """Reviewing a request: approve it, or reject it with a reason the applicant sees."""

    class Meta:
        model = LandlordApplication
        fields = ("status", "rejection_reason")

    def clean_status(self):
        status = self.cleaned_data["status"]
        changed = status != self.instance.status
        if changed and (self.instance.status != Status.PENDING or status == Status.WITHDRAWN):
            raise forms.ValidationError("Only a waiting request can be approved or rejected.")
        return status


class RegisterLandlordForm(PhoneInputMixin, forms.ModelForm):
    """Registers a landlord directly: their account (found or created) and organisation."""

    phone = phone_input_field()
    email = forms.EmailField(required=False)
    full_name = forms.CharField(max_length=150)

    class Meta:
        model = LandlordApplication
        fields = ("organisation_name", "unit_count", "area")

    def clean(self):
        cleaned = super().clean()
        if self.errors:
            return cleaned
        found = {_find_account(cleaned.get(field)) for field in ("phone", "email")} - {None}
        if len(found) > 1:
            raise forms.ValidationError("The phone and the email belong to different accounts.")
        cleaned["account"] = found.pop() if found else None
        if cleaned["account"] is not None:
            try:
                landlords.check_can_apply(cleaned["account"])
            except ValidationError as error:
                raise forms.ValidationError(_messages(error)) from None
        return cleaned


def _find_account(identifier):
    if not identifier:
        return None
    try:
        return User.objects.get_by_phone_or_email(identifier)
    except User.DoesNotExist:
        return None


@admin.register(LandlordApplication)
class LandlordApplicationAdmin(admin.ModelAdmin):
    list_display = (
        "organisation_name",
        "user",
        "unit_count",
        "area",
        "status",
        "source",
        "created_at",
    )
    list_filter = ("status", "source")
    search_fields = ("organisation_name", "user__full_name", "area")
    ordering = ("-created_at",)
    actions = ("approve_selected",)
    readonly_fields = (
        "user",
        "organisation_name",
        "unit_count",
        "area",
        "source",
        "reviewed_by",
        "reviewed_at",
        "organisation",
        "created_at",
    )

    def get_form(self, request, obj=None, **kwargs):
        kwargs["form"] = RegisterLandlordForm if obj is None else LandlordApplicationForm
        return super().get_form(request, obj, **kwargs)

    def get_fields(self, request, obj=None):
        if obj is None:
            return ("phone", "email", "full_name", "organisation_name", "unit_count", "area")
        return (*self.readonly_fields, "status", "rejection_reason")

    def get_readonly_fields(self, request, obj=None):
        if obj is None:
            return ()
        if obj.status != Status.PENDING:
            return (*self.readonly_fields, "status", "rejection_reason")
        return self.readonly_fields

    def has_delete_permission(self, request, obj=None):
        return False

    def save_model(self, request, obj, form, change):
        if not change:
            landlords.register(request, obj, _account_for(form.cleaned_data))
            return
        try:
            if form.initial.get("status") == Status.PENDING:
                if obj.status == Status.APPROVED:
                    landlords.approve(request, obj)
                elif obj.status == Status.REJECTED:
                    landlords.reject(request, obj, obj.rejection_reason)
        except ValidationError as error:
            # Shown on the next page; the request stays as it was.
            self.message_user(request, " ".join(map(str, _messages(error))), messages.ERROR)
        obj.refresh_from_db()

    @admin.action(description="Approve the selected waiting requests")
    def approve_selected(self, request, queryset):
        approved = 0
        for application in queryset.filter(status=Status.PENDING):
            landlords.approve(request, application)
            approved += 1
        self.message_user(request, f"{approved} request(s) approved.", messages.SUCCESS)


def _account_for(cleaned):
    """The landlord's account, created when the phone and email are new."""
    if cleaned["account"] is not None:
        return cleaned["account"]
    return User.objects.create_user(
        phone=cleaned.get("phone") or None,
        email=cleaned.get("email") or None,
        full_name=cleaned["full_name"],
    )


def _messages(error):
    detail = error.detail
    if isinstance(detail, dict):
        return [message for values in detail.values() for message in values]
    return detail if isinstance(detail, list) else [detail]


@admin.register(TenantRequest)
class TenantRequestAdmin(ViewOnlyAdminMixin, admin.ModelAdmin):
    list_display = ("user", "organisation", "status", "created_at", "decided_at")
    list_filter = ("status",)
    search_fields = ("user__full_name", "organisation__name")
