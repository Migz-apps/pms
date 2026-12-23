"""Query counts of the sync pull, measured with three rows of everything: a query made
once per row shows up as a higher count, so a slow pattern fails here before it reaches
every phone."""

import pytest
from django.urls import reverse

from organisations.models import Membership, Role
from properties.models import Building, Floor, PropertyPhoto, Unit

ROWS = 3


@pytest.mark.django_db
def test_first_pull(make_organisation, client_for, django_assert_num_queries):
    _, owner = make_organisation()
    for number in range(ROWS - 1):
        other, _ = make_organisation(name=f"Homes {number}")
        Membership.objects.create(organisation=other, user=owner, role=Role.OWNER)
    for membership in Membership.objects.filter(user=owner):
        organisation = membership.organisation
        building = Building.objects.create(
            organisation=organisation, name="Block", address="KG 7 Ave"
        )
        for number in range(ROWS):
            Floor.objects.create(
                organisation=organisation, building=building, name=f"F{number}", level=number
            )
            Unit.objects.create(
                organisation=organisation,
                building=building,
                name=f"A{number}",
                unit_type="apartment",
            )
            PropertyPhoto.objects.create(
                organisation=organisation,
                building=building,
                image="photo.jpg",
                thumbnail="thumbnail.jpg",
                width=1600,
                height=1200,
                position=number,
            )

    # One query per synced record type (27 since step 13 added building assignments and
    # tasks with their history and photos).
    with django_assert_num_queries(27):
        response = client_for(owner).get(reverse("sync-pull"), {"cursor": "0"})

    changes = response.json()["changes"]
    assert len(changes["organisations"]) == ROWS
    assert len(changes["units"]) == ROWS * ROWS
