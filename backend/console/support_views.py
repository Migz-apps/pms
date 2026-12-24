from django.http import Http404
from rest_framework import status
from rest_framework.exceptions import ValidationError
from rest_framework.response import Response

from accounts.models import User
from audit import actions
from audit.services import record
from billing.models import Invoice, Payment
from console import records, search
from console.permissions import ConsoleView
from console.roles import PlatformPermission
from properties.models import Building
from tenancies.models import Lease


class SearchView(ConsoleView):
    """GET ?q=: people, buildings, payments and charges matching. Each search is audited by
    its kind (a contact or other text), never with what was typed."""

    def get(self, request):
        term = request.query_params.get("q", "").strip()
        if len(term) < search.SHORTEST_TERM:
            raise ValidationError({"q": "Type at least 2 characters."}, code="too_short")
        kind = "contact" if search.looks_like_contact(term) else "text"
        changes = {"kind": [None, kind]}
        record(actions.SUPPORT_SEARCHED, target=request.user, request=request, changes=changes)
        return Response(search.search(term))


class RecordView(ConsoleView):
    """GET: one record's page; 404 when it does not exist."""

    model = None
    page = None

    def get(self, request, pk):
        try:
            return Response(type(self).page(pk))
        except self.model.DoesNotExist:
            raise Http404 from None


class PersonView(RecordView):
    model = User
    page = staticmethod(records.person)


class BuildingView(RecordView):
    model = Building
    page = staticmethod(records.building)


class LeaseView(RecordView):
    model = Lease
    page = staticmethod(records.lease)


def _payment(pk):
    return search.payment_summary(
        search.money_records(Payment).select_related("receipt").get(pk=pk)
    )


def _charge(pk):
    return search.charge_summary(search.money_records(Invoice).get(pk=pk))


class PaymentView(RecordView):
    model = Payment
    page = staticmethod(_payment)


class ChargeView(RecordView):
    model = Invoice
    page = staticmethod(_charge)


class ContactView(ConsoleView):
    """POST: the person's full phone number and email, for support. Audited every time."""

    platform_permission = PlatformPermission.SHOW_CONTACTS

    def post(self, request, pk):
        user = User.objects.filter(pk=pk).first()
        if user is None:
            raise Http404
        record(actions.CONTACT_SHOWN, target=user, request=request)
        return Response({"phone": user.phone, "email": user.email}, status=status.HTTP_200_OK)
