"""Query counts of the invitation lists, measured with three rows."""

import pytest
from django.urls import reverse

from organisations.models import Role
from properties.models import Building

ROWS = 3


@pytest.mark.django_db
def test_member_invitations_list(make_organisation, client_for, django_assert_num_queries):
    organisation, owner = make_organisation()
    client = client_for(owner, organisation)
    building = Building.objects.create(organisation=organisation, name="Heights", address="KG 1")
    for number in range(ROWS):
        client.post(
            reverse("member-invitation-list"),
            {
                "contact": f"staff{number}@example.com",
                "role": Role.STAFF,
                "buildings": [str(building.pk)],
            },
            format="json",
        )

    # The caller's membership, the invitations with who invited, their buildings.
    with django_assert_num_queries(3):
        response = client.get(reverse("member-invitation-list"))

    assert len(response.json()["results"]) == ROWS


@pytest.mark.django_db
def test_my_invitations_list(make_organisation, make_user, client_for, django_assert_num_queries):
    person = make_user(landlord=False, email="aline@example.com")
    for number in range(ROWS):
        organisation, owner = make_organisation(name=f"Homes {number}")
        client_for(owner, organisation).post(
            reverse("member-invitation-list"), {"contact": "aline@example.com", "role": Role.STAFF}
        )

    with django_assert_num_queries(1):
        response = client_for(person).get(reverse("my-invitation-list"))

    assert len(response.json()["results"]) == ROWS
