import pytest

from accounts.senders import MemorySender
from notifications.push_senders import MemorySender as MemoryPushSender
from properties.address_lookup import MemoryLookup


@pytest.fixture(autouse=True)
def _codes_stay_in_memory(settings):
    """Tests never log or send one-time codes; `sent_codes` shows what would have gone out."""
    settings.SIGN_IN_CODE_SENDER = "memory"
    MemorySender.outbox.clear()


@pytest.fixture(autouse=True)
def _no_internet_lookups(settings):
    """Tests never call OpenStreetMap; set MemoryLookup.answers to answer a search."""
    settings.ADDRESS_LOOKUP = "memory"
    MemoryLookup.answers.clear()
    MemoryLookup.calls.clear()


@pytest.fixture(autouse=True)
def _photos_in_a_temporary_folder(settings, tmp_path):
    """Uploaded test photos never land in the development media folder."""
    settings.MEDIA_ROOT = tmp_path / "media"


@pytest.fixture(autouse=True)
def _pushes_stay_in_memory(settings):
    """Tests never send pushes; `sent_pushes` shows what would have gone out."""
    settings.PUSH_SENDER = "memory"
    MemoryPushSender.outbox.clear()
    MemoryPushSender.outcomes.clear()


@pytest.fixture(autouse=True)
def _no_monitoring(settings):
    """Tests record no errors, timings or job runs; monitoring tests switch it back on."""
    settings.MONITORING_ENABLED = False


@pytest.fixture
def sent_pushes():
    return MemoryPushSender.outbox


@pytest.fixture
def sent_codes():
    return MemorySender.outbox
