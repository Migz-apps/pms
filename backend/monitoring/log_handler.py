import logging

from core.request_id import NO_REQUEST

# Loggers whose records are never recorded: recording's own warnings would loop, and the
# database's are about the queries recording itself makes.
IGNORED_LOGGERS = ("monitoring", "django.db.backends")


class DatabaseErrorHandler(logging.Handler):
    """Records every error logged with its exception (an unhandled error in a view, the API's
    error handler, a failed job) as a server error on the console's Errors page."""

    def emit(self, record):
        if not record.exc_info or record.name.startswith(IGNORED_LOGGERS):
            return
        try:
            # Logging is set up before Django loads its apps: the recording modules, which
            # use the models, are imported when the first error arrives.
            from monitoring import errors
            from monitoring.context import current_request, endpoint_of, user_id_of
            from monitoring.occurrences import server_occurrence

            request = current_request.get()
            request_id = getattr(record, "request_id", NO_REQUEST)
            errors.record(
                server_occurrence(
                    record.exc_info,
                    request_id="" if request_id == NO_REQUEST else request_id,
                    endpoint=endpoint_of(request),
                    user_id=user_id_of(request),
                )
            )
        except Exception:
            self.handleError(record)
