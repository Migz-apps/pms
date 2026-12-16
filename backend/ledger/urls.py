from django.urls import path

from ledger.views import BalanceListView

urlpatterns = [
    path("balances", BalanceListView.as_view(), name="balance-list"),
]
