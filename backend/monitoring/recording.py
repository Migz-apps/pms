"""Whether and where the platform records about itself (monitoring.models).

Records go through their own database connection, MONITORING_DB, which commits each write at
once: the request or job that failed is rolled back, its error record is not. Recording never
breaks what it records: a failure to record is only written to the server log.
"""

import functools
import logging

from django.conf import settings

MONITORING_DB = "monitoring"

logger = logging.getLogger(__name__)


def enabled():
    """Off in tests (conftest), except in the tests of recording itself."""
    return settings.MONITORING_ENABLED


def never_fails(function):
    """Runs `function` only while recording is on, and never lets it raise."""

    @functools.wraps(function)
    def safe(*args, **kwargs):
        if not enabled():
            return None
        try:
            return function(*args, **kwargs)
        except Exception:
            logger.warning("Could not record (%s).", function.__name__, exc_info=True)
            return None

    return safe
