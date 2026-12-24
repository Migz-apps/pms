from django.contrib import admin
from django.urls import include, path

urlpatterns = [
    path("admin/", admin.site.urls),
    path("api/v1/", include("core.urls")),
    path("api/v1/", include("accounts.urls")),
    path("api/v1/", include("countries.urls")),
    path("api/v1/", include("organisations.urls")),
    path("api/v1/", include("properties.urls")),
    path("api/v1/", include("tenancies.urls")),
    path("api/v1/", include("ledger.urls")),
    path("api/v1/", include("billing.urls")),
    path("api/v1/", include("maintenance.urls")),
    path("api/v1/", include("expenses.urls")),
    path("api/v1/", include("tasks.urls")),
    path("api/v1/", include("reports.urls")),
    path("api/v1/", include("imports.urls")),
    path("api/v1/", include("notifications.urls")),
    path("api/v1/", include("monitoring.urls")),
    path("api/v1/", include("console.urls")),
    path("api/v1/", include("sync.urls")),
]
