from django import forms
from django.contrib import admin
from django.contrib.auth.admin import UserAdmin as BaseUserAdmin
from django.contrib.auth.forms import AdminUserCreationForm
from django.contrib.auth.forms import UserChangeForm as BaseUserChangeForm

from accounts.models import User
from countries.phone import normalize_phone

# Typed numbers may contain spaces and dashes; the stored number is at most 16 characters.
PHONE_INPUT_MAX_LENGTH = 32


def phone_input_field():
    return forms.CharField(label="Phone", required=False, max_length=PHONE_INPUT_MAX_LENGTH)


class PhoneInputMixin:
    """Accepts phone numbers as people type them (0788 123 456) and stores +250788123456."""

    def clean_phone(self):
        phone = self.cleaned_data.get("phone")
        return normalize_phone(phone) if phone else None


class UserCreationForm(PhoneInputMixin, AdminUserCreationForm):
    phone = phone_input_field()

    class Meta:
        model = User
        fields = ("phone", "email", "full_name")


class UserChangeForm(PhoneInputMixin, BaseUserChangeForm):
    phone = phone_input_field()

    class Meta:
        model = User
        fields = "__all__"


@admin.register(User)
class UserAdmin(BaseUserAdmin):
    form = UserChangeForm
    add_form = UserCreationForm
    list_display = ("phone", "email", "full_name", "is_staff", "is_active", "created_at")
    list_filter = ("is_staff", "is_superuser", "is_active")
    search_fields = ("phone", "email", "full_name")
    ordering = ("-created_at",)
    readonly_fields = ("id", "created_at", "updated_at", "last_login")
    fieldsets = (
        (None, {"fields": ("id", "phone", "email", "password")}),
        ("Profile", {"fields": ("full_name", "preferred_language")}),
        (
            "Permissions",
            {"fields": ("is_active", "is_staff", "is_superuser", "groups", "user_permissions")},
        ),
        ("Dates", {"fields": ("last_login", "created_at", "updated_at")}),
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
