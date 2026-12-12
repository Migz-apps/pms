import uuid
from datetime import timedelta

import pytest
from django.utils import timezone

from properties.models import Building
from sync.tests.test_push import change, push


@pytest.mark.django_db
def test_a_building_created_offline_without_coordinates_syncs(landlord):
    """The phone sends the empty coordinates as null, like any cleared field."""
    mutation = change(
        "buildings",
        "create",
        uuid.uuid4(),
        fields={
            "name": {"value": "Remera Flats"},
            "address": {"value": "CHIC building, Nyarugenge"},
            "landmark": {"value": ""},
            "latitude": {"value": None},
            "longitude": {"value": None},
        },
        organisation=landlord.organisation.pk,
    )

    (result,) = push(landlord.client, mutation)

    assert result["status"] == "applied", result
    assert Building.objects.get().latitude is None


@pytest.mark.django_db
def test_coordinates_can_be_removed_offline(landlord, make_building):
    building = make_building(landlord.organisation, latitude="-1.9", longitude="30.1")
    # Created well before the offline edit, so the edit is clearly the newer one.
    Building.objects.filter(pk=building.pk).update(created_at=timezone.now() - timedelta(hours=3))

    (result,) = push(
        landlord.client,
        change(
            "buildings",
            "update",
            building.pk,
            fields={
                "latitude": {"value": None, "base": "-1.900000"},
                "longitude": {"value": None, "base": "30.100000"},
            },
            minutes_ago=0,
        ),
    )

    assert result["status"] == "applied", result
    building.refresh_from_db()
    assert building.latitude is None
