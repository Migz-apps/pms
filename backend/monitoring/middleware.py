import time

from monitoring import timings
from monitoring.context import current_request, route_of, user_id_of
from monitoring.recording import enabled

MS_PER_SECOND = 1000


class TimingMiddleware:
    """Times every API request into its endpoint's hourly totals (slow ones are also kept on
    their own), and remembers the request being answered, so an error logged meanwhile is
    recorded with its endpoint and the person signed in."""

    def __init__(self, get_response):
        self.get_response = get_response

    def __call__(self, request):
        token = current_request.set(request)
        started = time.perf_counter()
        try:
            response = self.get_response(request)
        finally:
            current_request.reset(token)
        if enabled() and request.path.startswith(timings.API_PREFIX):
            timings.record(
                request.method,
                route_of(request),
                response.status_code,
                round((time.perf_counter() - started) * MS_PER_SECOND),
                request_id=getattr(request, "request_id", ""),
                user_id=user_id_of(request),
            )
        return response
