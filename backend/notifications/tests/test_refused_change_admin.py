"""#71: the platform team reads refused changes in the admin pages; superusers only."""

import pytest
from django.urls import reverse

from notifications.tests.test_refused_changes import refused  # noqa: F401 (fixture)
from sync.models import RefusedChange


@pytest.mark.django_db
@pytest.mark.usefixtures("refused")
def test_superusers_read_what_was_typed(make_user, client):
    client.force_login(make_user(landlord=False, is_staff=True, is_superuser=True))
    url = reverse("admin:sync_refusedchange_change", args=[RefusedChange.objects.get().pk])

    response = client.get(url)

    assert response.status_code == 200
    assert "Typed offline" in response.content.decode()


@pytest.mark.django_db
@pytest.mark.usefixtures("refused")
def test_other_staff_cannot(make_user, client):
    client.force_login(make_user(landlord=False, is_staff=True))

    assert client.get(reverse("admin:sync_refusedchange_changelist")).status_code == 403
