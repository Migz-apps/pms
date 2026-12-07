import pytest
from django.urls import reverse

from organisations.models import Role


@pytest.mark.django_db
def test_members_say_which_organisation_they_belong_to(make_organisation, add_member, client_for):
    first, owner = make_organisation("First")
    second, _ = make_organisation("Second")
    add_member(second, Role.MANAGER, user=owner)

    body = client_for(owner).get(reverse("sync-pull"), {"cursor": "0"}).json()

    by_organisation = {}
    for member in body["changes"]["memberships"]:
        by_organisation.setdefault(member["organisation"], set()).add(member["id"])
    assert set(by_organisation) == {str(first.id), str(second.id)}
    assert by_organisation[str(first.id)] == {str(m.id) for m in first.memberships.all()}
