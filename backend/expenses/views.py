from django.utils.dateparse import parse_date
from django.utils.translation import gettext_lazy as _
from rest_framework import mixins, status, viewsets
from rest_framework.decorators import action
from rest_framework.exceptions import PermissionDenied, ValidationError
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response

from core.api.idempotency import IdempotentCreateMixin
from expenses import photos, services
from expenses.models import Expense, ExpensePhoto
from expenses.serializers import (
    ExpensePhotoSerializer,
    ExpensePhotoUploadSerializer,
    ExpenseReversalSerializer,
    ExpenseSerializer,
)
from maintenance.views import photo_response
from organisations.permissions import MANAGERS_ONLY
from organisations.roles import Permission
from organisations.scoping import OrganisationScopedMixin


class RecordersOnlyMixin(OrganisationScopedMixin):
    """Money paid out is for owners and managers only."""

    permission_classes = (IsAuthenticated,)

    def initial(self, request, *args, **kwargs):
        super().initial(request, *args, **kwargs)
        if not self.active_membership.can(Permission.RECORD_MONEY):
            raise PermissionDenied(MANAGERS_ONLY, code="role_not_allowed")

    def get_serializer_context(self):
        context = super().get_serializer_context()
        if self.request is not None and self.request.user.is_authenticated:
            context["organisation"] = self.active_membership.organisation
        return context


def _day(params, name):
    value = params.get(name)
    if not value:
        return None
    day = parse_date(value)
    if day is None:
        raise ValidationError({name: _("Enter a date as YYYY-MM-DD.")}, code="invalid")
    return day


class ExpenseViewSet(
    IdempotentCreateMixin,
    RecordersOnlyMixin,
    mixins.ListModelMixin,
    mixins.RetrieveModelMixin,
    mixins.CreateModelMixin,
    viewsets.GenericViewSet,
):
    """Money paid out, for owners and managers only. The list narrows with ?repair=<id>,
    ?building=<id>, ?category=<category> and the days paid ?from=<date>&to=<date>.
    POST records one; POST {reverses, reason} undoes one."""

    queryset = Expense.objects.all()

    def _reversing(self):
        return self.action == "create" and "reverses" in self.request.data

    def get_serializer_class(self):
        return ExpenseReversalSerializer if self._reversing() else ExpenseSerializer

    def get_queryset(self):
        queryset = super().get_queryset()
        if self.action != "list":
            return queryset
        params = self.request.query_params
        for name in ("repair", "building", "category"):
            if params.get(name):
                queryset = queryset.filter(**{name: params[name]})
        start, end = _day(params, "from"), _day(params, "to")
        if start is not None:
            queryset = queryset.filter(paid_on__gte=start)
        if end is not None:
            queryset = queryset.filter(paid_on__lte=end)
        return queryset

    def perform_create(self, serializer):
        service = services.reverse if self._reversing() else services.record
        serializer.instance = service(self.request, self.active_membership, serializer)


class ExpensePhotoUploadMixin:
    """Below IdempotentCreateMixin, which wraps this upload."""

    def create(self, request, *args, **kwargs):
        upload = ExpensePhotoUploadSerializer(
            data=request.data, context=self.get_serializer_context()
        )
        upload.is_valid(raise_exception=True)
        data = upload.validated_data
        photo = photos.add(request, data["expense"], data["photo"], actor=self.active_membership)
        return Response(ExpensePhotoSerializer(photo).data, status=status.HTTP_201_CREATED)


class ExpensePhotoViewSet(
    IdempotentCreateMixin,
    RecordersOnlyMixin,
    ExpensePhotoUploadMixin,
    mixins.ListModelMixin,
    mixins.RetrieveModelMixin,
    mixins.DestroyModelMixin,
    viewsets.GenericViewSet,
):
    """Photos of receipts (?expense=<id> for one expense's). Uploading one needs a
    connection; send it as multipart form data (expense, photo), with an Idempotency-Key so
    a retried upload is stored once."""

    queryset = ExpensePhoto.objects.order_by("created_at")
    serializer_class = ExpensePhotoSerializer

    def get_queryset(self):
        queryset = super().get_queryset()
        expense = self.request.query_params.get("expense")
        if expense and self.action == "list":
            queryset = queryset.filter(expense=expense)
        return queryset

    def perform_destroy(self, instance):
        photos.delete(self.request, instance, actor=self.active_membership)

    @action(detail=True, methods=["get"])
    def file(self, request, pk=None):
        """The image: ?size=thumbnail for the small version."""
        return photo_response(self.get_object(), request.query_params.get("size"))
