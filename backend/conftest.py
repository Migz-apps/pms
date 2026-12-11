import pytest

from accounts.senders import MemorySender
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


@pytest.fixture
def sent_codes():
    return MemorySender.outbox
