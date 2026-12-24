"""Landlord approvals in the console: waiting requests, approve, reject with a reason, and
registering a landlord directly."""

import pytest
from django.urls import reverse

from accounts.models import User
from console.tests.conftest import console_client
from organisations.models import LandlordApplication, Membership, Role

pytestmark = pytest.mark.django_db

APPLICATIONS = reverse("console-applications")
Status = LandlordApplication.Status


@pytest.fixture
def support(make_member):
    return console_client(make_member())


def apply(phone, name="Kigali Homes"):
    user = User.objects.create_user(phone=phone, full_name="Applicant")
    return LandlordApplication.objects.create(
        user=user, organisation_name=name, unit_count=4, area="Kicukiro"
    )


def test_waiting_requests_are_listed_with_the_applicant(support):
    application = apply("+250788350001")
    approved = apply("+250788350002", name="Approved one")
    approved.status = Status.APPROVED
    approved.save()

    results = support.get(APPLICATIONS).json()["results"]

    assert [item["id"] for item in results] == [str(application.pk)]
    assert results[0]["applicant"]["contact"] == "+250******001"


def test_approving_creates_the_landlords_organisation(support):
    application = apply("+250788350003")

    response = support.post(reverse("console-approve", args=[application.pk]))

    assert response.status_code == 200
    assert response.json()["status"] == Status.APPROVED
    assert response.json()["reviewed_by"] == "Team Member"
    assert Membership.objects.get(user=application.user).role == Role.OWNER


def test_rejecting_needs_a_reason(support):
    application = apply("+250788350004")
    url = reverse("console-reject", args=[application.pk])

    assert support.post(url, {"reason": " "}).status_code == 400
    response = support.post(url, {"reason": "We could not reach you."})

    assert response.json()["status"] == Status.REJECTED
    assert response.json()["rejection_reason"] == "We could not reach you."


def test_a_landlord_is_registered_directly_with_a_new_account(support):
    body = {
        "full_name": "Eric Habimana",
        "identifier": "0788 350 005",
        "organisation_name": "Eric Homes",
        "unit_count": 6,
        "area": "Remera",
    }

    response = support.post(APPLICATIONS, body)

    assert response.status_code == 201
    assert response.json()["status"] == Status.APPROVED
    assert response.json()["source"] == LandlordApplication.Source.ADMIN
    assert response.json()["applicant"]["full_name"] == "Eric Habimana"


def test_a_platform_account_cannot_be_registered_as_a_landlord(support, make_member):
    make_member(phone="+250788350006")
    body = {
        "full_name": "Team",
        "identifier": "+250788350006",
        "organisation_name": "Mine",
        "unit_count": 1,
        "area": "Kigali",
    }

    assert support.post(APPLICATIONS, body).status_code == 403


def test_query_count_of_the_requests(support, django_assert_num_queries):
    for number in range(3):
        apply(f"+25078835010{number}")

    # Session, account, member, the page, then the session renewal.
    with django_assert_num_queries(7):
        response = support.get(APPLICATIONS)

    assert len(response.json()["results"]) == 3
