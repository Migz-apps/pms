from django.contrib import admin

from countries.models import Country


@admin.register(Country)
class CountryAdmin(admin.ModelAdmin):
    list_display = ("code", "name", "currency", "calling_code", "default_language", "timezone")
    search_fields = ("code", "name")
