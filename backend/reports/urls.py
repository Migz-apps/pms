from django.urls import path

from reports.views import IncomeExpensesView, StatementView

urlpatterns = [
    path("reports/income-expenses", IncomeExpensesView.as_view(), name="income-expenses"),
    path("reports/statement", StatementView.as_view(), name="statement"),
]
