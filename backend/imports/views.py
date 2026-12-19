from collections import defaultdict

from rest_framework import status, viewsets
from rest_framework.decorators import action
from rest_framework.exceptions import ErrorDetail, ValidationError
from rest_framework.permissions import BasePermission, IsAuthenticated
from rest_framework.response import Response

from core.api.idempotency import IdempotentCreateMixin
from imports import services
from imports.serializers import ImportSerializer
from organisations.permissions import MANAGERS_ONLY
from organisations.scoping import OrganisationScopedMixin, get_active_membership


class CanImport(BasePermission):
    message = MANAGERS_ONLY
    code = "role_not_allowed"

    def has_permission(self, request, view):
        return services.can_import(get_active_membership(request))


def _row_errors(results):
    """Errors of the rows not valid, by position: "rows.<index>.<field>" once flattened."""
    rows = {}
    for index, result in enumerate(results):
        fields = defaultdict(list)
        for error in result["errors"]:
            name = error["field"] or "non_field_errors"
            fields[name].append(ErrorDetail(error["message"], code=error["code"]))
        if fields:
            rows[str(index)] = dict(fields)
    return rows


class ImportSaveMixin:
    """Below IdempotentCreateMixin, which wraps saving."""

    def _run(self, request, *, commit):
        serializer = self.get_serializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        return services.run_import(
            request, self.active_membership, serializer.validated_data["rows"], commit=commit
        )

    def create(self, request, *args, **kwargs):
        results, counts, valid = self._run(request, commit=True)
        if not valid:
            raise ValidationError({"rows": _row_errors(results)})
        return Response({"counts": counts}, status=status.HTTP_201_CREATED)


class ImportViewSet(
    IdempotentCreateMixin, ImportSaveMixin, OrganisationScopedMixin, viewsets.GenericViewSet
):
    """POST imports/check {rows}: what the import would make, row by row, with every
    problem; nothing is saved. POST imports {rows}, with an Idempotency-Key: the same
    import, saved as a whole, or refused as a whole while a row is not valid."""

    serializer_class = ImportSerializer
    permission_classes = (IsAuthenticated, CanImport)

    @action(detail=False, methods=["post"])
    def check(self, request):
        results, counts, valid = self._run(request, commit=False)
        return Response({"valid": valid, "rows": results, "counts": counts})
