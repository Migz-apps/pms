"""Reports of the active organisation (X-Organisation-ID header), for owners and managers:
the income and expenses of a period, and the statement of a period as a PDF. Online only:
they are summed from the server's ledger."""

from django.http import HttpResponse
from django.utils import timezone
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response
from rest_framework.views import APIView

from ledger.views import CanSeeMoney
from organisations.scoping import get_active_membership
from reports.figures import expenses_of, income_and_expenses, lease_rows
from reports.periods import period_from
from reports.statement_pdf import Statement, statement_pdf
from tenancies.models import Lease


def _amounts(amounts):
    return [{"name": name, "amount": amount.as_api()} for name, amount in amounts.items()]


class ReportView(APIView):
    permission_classes = (IsAuthenticated, CanSeeMoney)

    def period(self, request):
        organisation = get_active_membership(request).organisation
        return organisation, period_from(request.query_params, organisation)


class IncomeExpensesView(ReportView):
    """GET /reports/income-expenses?from=<date>&to=<date>[&building=<id>]: what was charged
    by kind, the money received, the money paid out by category, and the net."""

    def get(self, request):
        organisation, period = self.period(request)
        figures = income_and_expenses(organisation, period)
        return Response(
            {
                "from": period.start,
                "to": period.end,
                "building": None if period.building is None else str(period.building.pk),
                "charged": _amounts(figures.charged),
                "charged_total": figures.charged_total.as_api(),
                "received": figures.received.as_api(),
                "paid_out": _amounts(figures.paid_out),
                "paid_out_total": figures.paid_out_total.as_api(),
                "net": figures.net.as_api(),
            }
        )


class StatementView(ReportView):
    """GET /reports/statement?from=<date>&to=<date>[&building=<id>]: the statement as a
    PDF, in the reader's language (Accept-Language), like receipts."""

    def get(self, request):
        organisation, period = self.period(request)
        rows = lease_rows(organisation, period)
        found = Lease.objects.select_related("tenant", "unit__building").in_bulk(
            [row.lease_id for row in rows]
        )
        leases = {str(pk): lease for pk, lease in found.items()}
        statement = Statement(
            organisation=organisation,
            period=period,
            figures=income_and_expenses(organisation, period),
            rows=[(leases[row.lease_id], row) for row in rows],
            expenses=expenses_of(organisation, period),
            made_on=timezone.localdate(),
        )
        response = HttpResponse(statement_pdf(statement), content_type="application/pdf")
        name = f"statement-{period.start:%Y%m%d}-{period.end:%Y%m%d}.pdf"
        response["Content-Disposition"] = f'attachment; filename="{name}"'
        response["X-Content-Type-Options"] = "nosniff"
        response["Cache-Control"] = "private, no-store"
        return response
