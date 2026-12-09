import pytest
from django.urls import reverse

from audit.models import AuditEvent
from organisations.models import LandlordApplication, Membership, Organisation, Role

APPLY_URL = reverse("landlord-application-list")
ORGANISATIONS_URL = reverse("organisation-list")
REQUEST = {"organisation_name": "Kigali Homes", "unit_count": 12, "area": "Kicukiro"}
Status = LandlordApplication.Status


@pytest.fixture
def applicant(make_user):
    return make_user(landlord=False, full_name="Aline")


@pytest.fixture
def superuser_client(client):
    from accounts.models import User

    admin = User.objects.create_superuser(phone="+250722000000", password="a-long-test-password")
    client.force_login(admin)
    return client


@pytest.mark.django_db
def test_a_request_waits_for_review(applicant, client_for):
    response = client_for(applicant).post(APPLY_URL, REQUEST, format="json")

    assert response.status_code == 201
    assert response.json()["status"] == "pending"
    assert not Organisation.objects.exists()
    assert AuditEvent.objects.filter(action="landlord.applied").exists()


@pytest.mark.django_db
def test_only_one_request_waits_at_a_time(applicant, client_for):
    client = client_for(applicant)
    client.post(APPLY_URL, REQUEST, format="json")

    response = client.post(APPLY_URL, REQUEST, format="json")

    assert response.status_code == 400
    assert response.json()["errors"][0]["code"] == "application_pending"


@pytest.mark.django_db
def test_organisations_cannot_be_created_before_approval(applicant, client_for):
    response = client_for(applicant).post(
        ORGANISATIONS_URL, {"name": "Flats", "country": "RW"}, format="json"
    )

    assert response.status_code == 403
    assert response.json()["code"] == "landlord_not_approved"


@pytest.mark.django_db
def test_approving_in_the_admin_creates_the_organisation(applicant, client_for, superuser_client):
    client_for(applicant).post(APPLY_URL, REQUEST, format="json")
    application = LandlordApplication.objects.get()

    superuser_client.post(
        reverse("admin:organisations_landlordapplication_change", args=[application.pk]),
        {"status": "approved", "rejection_reason": ""},
    )

    application.refresh_from_db()
    assert application.status == Status.APPROVED
    membership = Membership.objects.get(user=applicant)
    assert (membership.organisation.name, membership.role) == ("Kigali Homes", Role.OWNER)
    assert application.organisation == membership.organisation
    roles = client_for(applicant).get(reverse("my-roles")).json()
    assert [r["portal"] for r in roles["roles"]] == ["landlord"]
    assert roles["is_landlord"] is True


@pytest.mark.django_db
def test_a_rejection_needs_a_reason(applicant, client_for, superuser_client):
    client_for(applicant).post(APPLY_URL, REQUEST, format="json")
    application = LandlordApplication.objects.get()
    url = reverse("admin:organisations_landlordapplication_change", args=[application.pk])

    superuser_client.post(url, {"status": "rejected", "rejection_reason": ""})
    application.refresh_from_db()
    assert application.status == Status.PENDING

    superuser_client.post(url, {"status": "rejected", "rejection_reason": "Unknown area."})
    application.refresh_from_db()
    assert (application.status, application.rejection_reason) == (Status.REJECTED, "Unknown area.")
    assert not Organisation.objects.exists()


@pytest.mark.django_db
def test_the_team_can_register_a_landlord_directly(superuser_client):
    from accounts.models import User

    response = superuser_client.post(
        reverse("admin:organisations_landlordapplication_add"),
        {"phone": "0788 555 111", "email": "", "full_name": "Jean", **REQUEST},
    )

    assert response.status_code == 302
    landlord = User.objects.get_by_phone_or_email("+250788555111")
    application = LandlordApplication.objects.get(user=landlord)
    assert (application.status, application.source) == (Status.APPROVED, "admin")
    assert Membership.objects.get(user=landlord).role == Role.OWNER
    assert AuditEvent.objects.filter(action="landlord.registered").exists()


@pytest.mark.django_db
def test_registering_an_existing_landlord_again_is_refused(make_user, superuser_client):
    landlord = make_user(full_name="Jean")

    response = superuser_client.post(
        reverse("admin:organisations_landlordapplication_add"),
        {"phone": landlord.phone, "email": "", "full_name": "Jean", **REQUEST},
    )

    assert response.status_code == 200
    assert LandlordApplication.objects.filter(user=landlord).count() == 1
