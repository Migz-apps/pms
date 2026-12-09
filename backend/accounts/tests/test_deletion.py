import pytest
from django.core.management import call_command
from django.urls import reverse
from django.utils import timezone

from accounts.deletion import GRACE_PERIOD, complete_deletion
from accounts.models import DeviceToken, User
from audit.models import AuditEvent
from organisations.models import Membership, Organisation, Role, TenantRequest

DELETION_URL = reverse("me-deletion")


def make_overdue(user):
    User.objects.filter(pk=user.pk).update(
        deletion_requested_at=timezone.now() - GRACE_PERIOD - timezone.timedelta(minutes=1)
    )


@pytest.mark.django_db
def test_asking_signs_out_everywhere_and_waits(make_user, client_for):
    user = make_user(landlord=False)
    DeviceToken.objects.create(user=user)

    response = client_for(user).post(DELETION_URL)

    assert response.status_code == 202
    user.refresh_from_db()
    assert user.deletion_requested_at is not None
    assert user.deleted_at is None
    assert not DeviceToken.objects.filter(user=user).exists()
    assert AuditEvent.objects.filter(action="account.deletion_requested").exists()


@pytest.mark.django_db
def test_the_only_owner_of_a_team_must_hand_over_first(make_organisation, add_member, client_for):
    organisation, owner = make_organisation("Kigali Homes")
    add_member(organisation, Role.MANAGER)

    response = client_for(owner).post(DELETION_URL)

    assert response.status_code == 400
    assert response.json()["errors"][0]["code"] == "transfer_ownership_first"
    assert "Kigali Homes" in response.json()["errors"][0]["message"]


@pytest.mark.django_db
def test_two_owners_can_each_leave(make_organisation, add_member, client_for):
    organisation, owner = make_organisation()
    add_member(organisation, Role.OWNER)

    assert client_for(owner).post(DELETION_URL).status_code == 202


@pytest.mark.django_db
def test_nothing_is_erased_during_the_grace_period(make_user):
    user = make_user(landlord=False)
    User.objects.filter(pk=user.pk).update(deletion_requested_at=timezone.now())

    call_command("complete_account_deletions")

    user.refresh_from_db()
    assert user.deleted_at is None
    assert user.phone is not None


@pytest.mark.django_db
def test_overdue_accounts_are_erased_but_kept_for_records(make_user):
    user = make_user(landlord=False, full_name="Aline", email="aline@example.com")
    phone = user.phone
    make_overdue(user)

    call_command("complete_account_deletions")

    user.refresh_from_db()
    assert (user.phone, user.email, user.full_name) == (None, None, "")
    assert user.deleted_at is not None
    assert not user.is_active
    assert not user.has_usable_password()
    assert str(user) == "Deleted user"
    with pytest.raises(User.DoesNotExist):
        User.objects.get_by_phone_or_email(phone)
    assert AuditEvent.objects.filter(action="account.deleted", target_id=str(user.pk)).exists()


@pytest.mark.django_db
def test_the_same_phone_can_sign_up_again_after_erasure(make_user):
    user = make_user(landlord=False)
    phone = user.phone
    make_overdue(user)
    complete_deletion(user)

    assert User.objects.create_user(phone=phone).pk != user.pk


@pytest.mark.django_db
def test_an_organisation_with_no_one_left_is_closed(make_organisation):
    organisation, owner = make_organisation()
    make_overdue(owner)

    complete_deletion(owner)

    organisation.refresh_from_db()
    assert organisation.closed_at is not None
    assert not Membership.objects.filter(organisation=organisation).exists()
    assert Organisation.objects.filter(pk=organisation.pk).exists()


@pytest.mark.django_db
def test_leaving_a_team_keeps_the_organisation_open(make_organisation, add_member):
    organisation, _owner = make_organisation()
    manager = add_member(organisation, Role.MANAGER).user
    make_overdue(manager)

    complete_deletion(manager)

    organisation.refresh_from_db()
    assert organisation.closed_at is None
    assert not Membership.objects.filter(user=manager).exists()


@pytest.mark.django_db
def test_open_tenant_requests_are_withdrawn(make_organisation, make_user):
    organisation, _owner = make_organisation()
    renter = make_user(landlord=False)
    TenantRequest.objects.create(user=renter, organisation=organisation)
    make_overdue(renter)

    complete_deletion(renter)

    assert TenantRequest.objects.get().status == TenantRequest.Status.WITHDRAWN


@pytest.mark.django_db
def test_becoming_the_only_owner_meanwhile_stops_the_erasure(make_organisation, add_member):
    organisation, owner = make_organisation()
    add_member(organisation, Role.STAFF)
    make_overdue(owner)

    assert complete_deletion(owner) is False
    owner.refresh_from_db()
    assert owner.deleted_at is None
