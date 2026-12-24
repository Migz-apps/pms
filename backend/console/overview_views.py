from rest_framework.response import Response

from console.figures import current_figures, earnings, growth
from console.permissions import ConsoleView


class OverviewView(ConsoleView):
    """GET: what the platform holds now, and its growth over the last 12 months."""

    def get(self, request):
        return Response({"now": current_figures(), "months": growth()})


class EarningsView(ConsoleView):
    """GET: rent recorded through the platform per month; platform fees and subscriptions
    once online payments exist."""

    def get(self, request):
        return Response(earnings())
