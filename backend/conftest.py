import pytest

from accounts.senders import MemorySender


@pytest.fixture(autouse=True)
def _codes_stay_in_memory(settings):
    """Tests never log or send one-time codes; `sent_codes` shows what would have gone out."""
    settings.SIGN_IN_CODE_SENDER = "memory"
    MemorySender.outbox.clear()


@pytest.fixture
def sent_codes():
    return MemorySender.outbox
