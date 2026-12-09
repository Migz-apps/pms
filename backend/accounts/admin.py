from http import HTTPStatus

from django import forms
from django.contrib import admin
from django.contrib.auth.admin import UserAdmin as BaseUserAdmin
from django.contrib.auth.forms import AdminUserCreationForm
from django.contrib.auth.forms import UserChangeForm as BaseUserChangeForm
from django.core.exceptions import ValidationError
from django.db.models import Q

from accounts.encryption import contact_fingerprint
from accounts.models import User
from accounts.services import HIDDEN
from audit import actions
from audit.services import record
from countries.phone import normalize_phone

# Typed numbers may contain spaces and dashes; the stored number is at most 16 characters.
PHONE_INPUT_MAX_LENGTH = 32
NEEDS_PHONE_OR_EMAIL = "Enter a phone number or an email address."


def phone_input_field():
    return forms.CharField(label="Phone", required=False, max_length=PHONE_INPUT_MAX_LENGTH)


class PhoneInputMixin:
    """Accepts phone numbers as people type them (0788 123 456) and stores +250788123456."""

    def clean_phone(self):
        phone = self.cleaned_data.get("phone")
        return normalize_phone(phone) if phone else None

    def clean(self):
        cleaned = super().clean()
        # The database rule also allows erased (deleted) accounts, so forms skip it.
        erased = getattr(self.instance, "deleted_at", None)
        if not cleaned.get("phone") and not cleaned.get("email") and not erased:
            raise ValidationError(NEEDS_PHONE_OR_EMAIL, code="phone_or_email_required")
        return cleaned


class UserCreationForm(PhoneInputMixin, AdminUserCreationForm):
    phone = phone_input_field()
    email = forms.EmailField(required=False)

    class Meta:
        model = User
        fields = ("phone", "email", "full_name")


class UserChangeForm(PhoneInputMixin, BaseUserChangeForm):
    phone = phone_input_field()
    email = forms.EmailField(required=False)

    class Meta:
        model = User
        fields = "__all__"


@admin.register(User)
class UserAdmin(BaseUserAdmin):
    form = UserChangeForm
    add_form = UserCreationForm
    list_display = ("phone", "email", "full_name", "is_staff", "is_active", "created_at")
    list_filter = ("is_staff", "is_superuser", "is_active")
    # Names by any part; phones and emails (encrypted) only when typed in full.
    search_fields = ("full_name",)
    ordering = ("-created_at",)
    readonly_fields = (
        "id",
        "created_at",
        "updated_at",
        "last_login",
        "deletion_requested_at",
        "deleted_at",
    )
    fieldsets = (
        (None, {"fields": ("id", "phone", "email", "password")}),
        ("Profile", {"fields": ("full_name", "preferred_language")}),
        (
            "Permissions",
            {"fields": ("is_active", "is_staff", "is_superuser", "groups", "user_permissions")},
        ),
        (
            "Dates",
            {
                "fields": (
                    "last_login",
                    "created_at",
                    "updated_at",
                    "deletion_requested_at",
                    "deleted_at",
                )
            },
        ),
    )
    add_fieldsets = (
        (
            None,
            {
                "classes": ("wide",),
                "fields": (
                    "phone",
                    "email",
                    "full_name",
                    "usable_password",
                    "password1",
                    "password2",
                ),
            },
        ),
    )

    def save_model(self, request, obj, form, change):
        before = User.objects.get(pk=obj.pk) if change else None
        super().save_model(request, obj, form, change)
        if change:
            changes = admin_changes(before, obj, form.changed_data)
            if changes:
                record(
                    actions.ACCOUNT_CHANGED_IN_ADMIN, target=obj, request=request, changes=changes
                )
        else:
            record(actions.ACCOUNT_CREATED, target=obj, request=request)

    def user_change_password(self, request, id, form_url=""):
        response = super().user_change_password(request, id, form_url)
        # A redirect means the new password was saved.
        if request.method == "POST" and response.status_code == HTTPStatus.FOUND:
            record(
                actions.ACCOUNT_PASSWORD_SET_IN_ADMIN,
                target=User.objects.get(pk=id),
                request=request,
            )
        return response

    def get_search_results(self, request, queryset, search_term):
        results, may_have_duplicates = super().get_search_results(request, queryset, search_term)
        term = search_term.strip()
        if term:
            results |= queryset.filter(_exact_contact(term))
        return results, may_have_duplicates


def _exact_contact(term):
    """Accounts whose phone or email is exactly `term`, found through the fingerprints."""
    if "@" in term:
        return Q(email_fingerprint=contact_fingerprint("email", term))
    try:
        phone = normalize_phone(term)
    except ValidationError:
        return Q(pk__in=[])
    return Q(phone_fingerprint=contact_fingerprint("phone", phone))


# Flags whose before and after values are worth keeping; personal details are only named.
VISIBLE_ADMIN_FIELDS = ("is_active", "is_staff", "is_superuser", "preferred_language")


def admin_changes(before, after, changed_fields):
    changes = {}
    for name in changed_fields:
        if name in VISIBLE_ADMIN_FIELDS:
            changes[name] = [getattr(before, name), getattr(after, name)]
        elif name in ("phone", "email", "full_name"):
            changes[name] = [HIDDEN, HIDDEN]
        elif name in ("groups", "user_permissions"):
            changes[name] = ["changed", "changed"]
    return changes
