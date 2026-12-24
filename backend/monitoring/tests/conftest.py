import pytest
from django.core.cache import cache
from django.db import connections

from monitoring.models import (
    BackupRun,
    EndpointHour,
    ErrorEvent,
    ErrorGroup,
    JobRun,
    JobState,
    SlowRequest,
)
from monitoring.recording import MONITORING_DB

RECORDED = (ErrorEvent, ErrorGroup, EndpointHour, SlowRequest, JobRun, JobState, BackupRun)

# Records go through the monitoring connection, which commits at once, outside the test's
# transaction: tests that record use both connections, and `recording` removes the rows.
uses_recording = pytest.mark.django_db(databases=["default", MONITORING_DB])


@pytest.fixture
def recording(settings):
    """Recording switched on (it is off in other tests), with throttles reset; whatever the
    monitoring connection committed is deleted afterwards.

    Change records committed by the monitoring connection through it too: the test's own
    connection would hold their row locks until the end of the test, and the clean-up would
    wait for them for ever."""
    settings.MONITORING_ENABLED = True
    cache.clear()
    yield
    for model in RECORDED:
        model.objects.using(MONITORING_DB).all().delete()


@pytest.fixture(autouse=True)
def _monitoring_connection_closed():
    """The monitoring connection stays open between requests (CONN_MAX_AGE); closed after
    each test, so the test database can be removed at the end."""
    yield
    connections[MONITORING_DB].close()


def recorded(model):
    return model.objects.using(MONITORING_DB)
