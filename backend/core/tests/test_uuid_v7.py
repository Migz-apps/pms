import time
import uuid

import pytest
from django.db import connection

UUID_V7 = 7
UUID_TIMESTAMP_BITS = 48


def generate_uuid_v7():
    with connection.cursor() as cursor:
        cursor.execute("SELECT uuid_generate_v7()")
        return cursor.fetchone()[0]


@pytest.mark.django_db
def test_database_generates_version_7_uuids():
    value = generate_uuid_v7()

    assert isinstance(value, uuid.UUID)
    assert value.version == UUID_V7
    assert value.variant == uuid.RFC_4122


@pytest.mark.django_db
def test_uuid_starts_with_current_time_in_milliseconds():
    before_ms = time.time_ns() // 1_000_000

    value = generate_uuid_v7()

    after_ms = time.time_ns() // 1_000_000
    embedded_ms = value.int >> (128 - UUID_TIMESTAMP_BITS)
    assert before_ms - 1000 <= embedded_ms <= after_ms + 1000


@pytest.mark.django_db
def test_uuids_are_unique():
    values = {generate_uuid_v7() for _ in range(500)}

    assert len(values) == 500
