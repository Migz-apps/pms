import uuid

import pytest
from django.urls import URLResolver, get_resolver, reverse

from organisations.models import OrganisationOwnedModel, Role
from organisations.scoping import OrganisationScopedMixin
from tenancies.tenant_views import TenantScopedMixin

MEMBERS_URL = reverse("membership-list")


def iter_views(patterns):
    for pattern in patterns:
        if isinstance(pattern, URLResolver):
            yield from iter_views(pattern.url_patterns)
        else:
            yield pattern.callback


def view_model(view_class):
    queryset = getattr(view_class, "queryset", None)
    if queryset is not None:
        return queryset.model
    serializer_class = getattr(view_class, "serializer_class", None)
    meta = getattr(serializer_class, "Meta", None)
    return getattr(meta, "model", None)


def test_every_view_of_organisation_data_is_scoped():
    """Guards against a new endpoint forgetting to filter by organisation."""
    checked, unscoped = set(), set()
    for callback in iter_views(get_resolver().url_patterns):
        view_class = getattr(callback, "cls", None)
        model = view_model(view_class) if view_class else None
        if model is None or not issubclass(model, OrganisationOwnedModel):
            continue
        checked.add(view_class.__name__)
        if not issubclass(view_class, (OrganisationScopedMixin, TenantScopedMixin)):
            unscoped.add(view_class.__name__)

    assert "MembershipViewSet" in checked
    assert not unscoped, (
        f"Views of organisation data without OrganisationScopedMixin or TenantScopedMixin: "
        f"{unscoped}"
    )


@pytest.mark.django_db
def test_missing_organisation_header_is_a_client_error(make_organisation, client_for):
    _, owner = make_organisation()

    response = client_for(owner).get(MEMBERS_URL)

    assert response.status_code == 400
    assert response.json()["errors"][0]["field"] == "X-Organisation-ID"
    assert response.json()["errors"][0]["code"] == "organisation_required"


@pytest.mark.django_db
def test_malformed_organisation_header_is_a_client_error(make_organisation, client_for):
    _, owner = make_organisation()
    client = client_for(owner)
    client.credentials(HTTP_X_ORGANISATION_ID="not-a-uuid")

    assert client.get(MEMBERS_URL).status_code == 400


@pytest.mark.django_db
def test_organisation_i_do_not_belong_to_is_not_found(make_organisation, client_for):
    _, owner = make_organisation("Mine")
    other, _ = make_organisation("Other")

    assert client_for(owner, other).get(MEMBERS_URL).status_code == 404


@pytest.mark.django_db
def test_organisation_that_does_not_exist_is_not_found(make_organisation, client_for):
    _, owner = make_organisation()
    client = client_for(owner)
    client.credentials(HTTP_X_ORGANISATION_ID=str(uuid.uuid4()))

    assert client.get(MEMBERS_URL).status_code == 404


@pytest.mark.django_db
def test_data_stays_inside_the_active_organisation(
    make_organisation, add_member, make_user, client_for
):
    user = make_user()
    first, _ = make_organisation("First")
    second, _ = make_organisation("Second")
    add_member(first, Role.MANAGER, user=user)
    second_membership = add_member(second, Role.MANAGER, user=user)
    second_staff = add_member(second, Role.STAFF)

    client = client_for(user, first)
    listed = {member["id"] for member in client.get(MEMBERS_URL).json()["results"]}

    assert listed == {str(m.id) for m in first.memberships.all()}
    for foreign in (second_membership, second_staff):
        url = reverse("membership-detail", args=[foreign.id])
        assert client.get(url).status_code == 404
        assert client.patch(url, {"role": Role.STAFF}).status_code == 404
        assert client.delete(url).status_code == 404
