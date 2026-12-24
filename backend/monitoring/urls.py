from django.urls import path

from monitoring.views import AppErrorView

urlpatterns = [
    path("app-errors", AppErrorView.as_view(), name="app-errors"),
]
