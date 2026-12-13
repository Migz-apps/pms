"""Query counts of list endpoints, measured with three rows: a query made once per row
shows up as a higher count, so a slow pattern fails here before it reaches users."""

import pytest
from django.urls import reverse
from rest_framework.test import APIClient

from accounts.models import DeviceToken

ROWS = 3


@pytest.mark.django_db
def test_devices_list(make_user, django_assert_num_queries):
    user = make_user(landlord=False)
    tokens = [
        DeviceToken.objects.create(user=user, device_name=f"Phone {n}")[1] for n in range(ROWS)
    ]
    client = APIClient()
    # Signed in with a real device token, which is how phones ask.
    client.credentials(HTTP_AUTHORIZATION=f"Bearer {tokens[0]}")

    with django_assert_num_queries(3):
        response = client.get(reverse("device-list"))

    assert len(response.json()) == ROWS
