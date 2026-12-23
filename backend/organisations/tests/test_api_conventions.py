import pytest
from django.urls import reverse
from rest_framework.request import Request
from rest_framework.test import APIRequestFactory

from audit.models import AuditEvent
from core.api.pagination import MAX_PAGE_SIZE, NewestFirstCursorPagination
from organisations.models import Role

MEMBERS_URL = reverse("membership-list")
INVITATIONS_URL = reverse("member-invitation-list")


@pytest.mark.django_db
def test_validation_errors_list_each_field_with_its_code(make_organisation, client_for):
    organisation, owner = make_organisation()

    response = client_for(owner, organisation).post(INVITATIONS_URL, {"contact": "0758 123 456"})

    assert response.status_code == 400
    body = response.json()
    assert body["code"] == "validation_error"
    assert {(e["field"], e["code"]) for e in body["errors"]} == {
        ("contact", "invalid_phone"),
        ("role", "required"),
    }


@pytest.mark.django_db
def test_permission_errors_keep_their_own_code(make_organisation, add_member, client_for):
    organisation, _ = make_organisation()
    staff = add_member(organisation, Role.STAFF)

    response = client_for(staff.user, organisation).post(
        INVITATIONS_URL, {"contact": "0788 000 111", "role": Role.STAFF}
    )

    assert response.status_code == 403
    assert response.json()["code"] == "role_not_allowed"


@pytest.mark.django_db
def test_lists_page_with_a_cursor_without_repeats(make_organisation, add_member, client_for):
    organisation, owner = make_organisation()
    for _ in range(4):
        add_member(organisation, Role.STAFF)
    client = client_for(owner, organisation)

    seen, url = [], f"{MEMBERS_URL}?page_size=2"
    while url:
        page = client.get(url).json()
        assert len(page["results"]) <= 2
        seen += [member["id"] for member in page["results"]]
        url = page["next"]

    assert len(seen) == len(set(seen)) == 5
    assert seen == sorted(seen, reverse=True)  # newest first


def test_page_size_is_capped():
    request = Request(APIRequestFactory().get("/", {"page_size": "100000"}))

    assert NewestFirstCursorPagination().get_page_size(request) == MAX_PAGE_SIZE == 200


@pytest.mark.django_db
def test_audit_events_carry_the_request_id(make_user, client_for):
    client = client_for(make_user())

    response = client.post(
        reverse("organisation-list"),
        {"name": "Flats", "country": "RW"},
        HTTP_X_REQUEST_ID="trace-me-1",
    )

    assert response["X-Request-ID"] == "trace-me-1"
    assert set(AuditEvent.objects.values_list("request_id", flat=True)) == {"trace-me-1"}
