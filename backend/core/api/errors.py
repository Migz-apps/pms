"""Every API error as RFC 9457 Problem Details (application/problem+json):

    {
      "type": "about:blank",
      "title": "Bad Request",
      "status": 400,
      "detail": "Some fields are not valid.",
      "code": "validation_error",
      "errors": [{"field": "phone", "code": "invalid_phone", "message": "..."}],
      "request_id": "4f1c..."
    }

`code` and each error's `code` are stable machine codes the app translates; messages are
for developers and logs.
"""

import http
import logging

from django.core.exceptions import PermissionDenied as DjangoPermissionDenied
from django.http import Http404
from django.utils.translation import gettext_lazy as _
from rest_framework import exceptions, status
from rest_framework.response import Response
from rest_framework.views import exception_handler

logger = logging.getLogger(__name__)

PROBLEM_CONTENT_TYPE = "application/problem+json"
VALIDATION_DETAIL = _("Some fields are not valid.")
INTERNAL_ERROR_DETAIL = _("Something went wrong on the server.")


def problem_exception_handler(exc, context):
    # DRF converts these Django exceptions internally; do the same to read their code.
    if isinstance(exc, Http404):
        exc = exceptions.NotFound()
    elif isinstance(exc, DjangoPermissionDenied):
        exc = exceptions.PermissionDenied()
    response = exception_handler(exc, context)
    request = context.get("request")
    if response is None:
        # Unexpected errors still answer in the same format, without revealing internals.
        logger.exception("Unhandled error in %s", context.get("view").__class__.__name__)
        return problem_response(
            status.HTTP_500_INTERNAL_SERVER_ERROR,
            "internal_error",
            INTERNAL_ERROR_DETAIL,
            request=request,
        )

    code, detail, errors = problem_parts(exc)
    return problem_response(
        response.status_code,
        code,
        detail,
        errors=errors,
        request=request,
        headers=response.headers,
    )


def problem_parts(exc):
    """(code, detail, errors) of a DRF exception, also used for per-change sync results."""
    if isinstance(exc, exceptions.ValidationError):
        return "validation_error", VALIDATION_DETAIL, flatten_errors(exc.detail)
    code = getattr(exc.detail, "code", getattr(exc, "default_code", "error"))
    return code, str(exc.detail), []


def problem_response(status_code, code, detail, *, errors=(), request=None, headers=None):
    body = {
        "type": "about:blank",
        "title": http.HTTPStatus(status_code).phrase,
        "status": status_code,
        "detail": detail,
        "code": code,
        "errors": list(errors),
        "request_id": getattr(request, "request_id", None),
    }
    response = Response(body, status=status_code, content_type=PROBLEM_CONTENT_TYPE)
    # Keep headers DRF set on the original response, such as WWW-Authenticate or Retry-After.
    for name, value in (headers or {}).items():
        if name.lower() != "content-type":
            response[name] = value
    return response


def flatten_errors(detail, path=""):
    """Nested DRF validation errors as a flat list with dotted field paths ("items.0.amount").
    Errors that concern no single field ("non_field_errors") get the field null."""
    if isinstance(detail, dict):
        return [
            error
            for key, value in detail.items()
            for error in flatten_errors(value, _join(path, key))
        ]
    if isinstance(detail, list):
        if all(isinstance(item, exceptions.ErrorDetail) for item in detail):
            return [_error(path, item) for item in detail]
        return [
            error
            for index, item in enumerate(detail)
            for error in flatten_errors(item, _join(path, str(index)))
        ]
    return [_error(path, detail)]


def _join(path, key):
    if key == "non_field_errors":
        return path
    return f"{path}.{key}" if path else key


def _error(path, detail):
    return {
        "field": path or None,
        "code": getattr(detail, "code", "invalid"),
        "message": str(detail),
    }
