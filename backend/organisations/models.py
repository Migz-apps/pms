from django.conf import settings
from django.db import models

from core.models import BaseModel
from countries.models import Country
from sync.models import SyncTrackedModel


class Organisation(SyncTrackedModel, BaseModel):
    """A landlord, agency or company. A single landlord is an organisation with one member."""

    name = models.CharField(max_length=150)
    # Fixed after creation: it decides the currency and rules of everything the organisation owns.
    country = models.ForeignKey(Country, on_delete=models.PROTECT, related_name="organisations")

    def __str__(self):
        return self.name


class OrganisationOwnedModel(SyncTrackedModel, BaseModel):
    """Base for every record that belongs to one organisation. Kept offline in the app.

    API views for these models must use organisations.scoping.OrganisationScopedMixin, and
    each table needs the sync triggers; tests fail if either is missing.
    """

    organisation = models.ForeignKey(
        Organisation, on_delete=models.CASCADE, related_name="%(class)ss"
    )

    class Meta:
        abstract = True


class Role(models.TextChoices):
    OWNER = "owner", "Owner"
    MANAGER = "manager", "Manager"
    STAFF = "staff", "Staff"


# Roles allowed to manage the organisation and its members.
MANAGING_ROLES = frozenset({Role.OWNER, Role.MANAGER})


class Membership(OrganisationOwnedModel):
    """A user's place in an organisation, with their role."""

    user = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="memberships"
    )
    role = models.CharField(max_length=16, choices=Role.choices)

    class Meta:
        constraints = (
            models.UniqueConstraint(
                fields=("organisation", "user"), name="membership_one_per_user"
            ),
        )

    def __str__(self):
        return f"{self.user} ({self.get_role_display()}) in {self.organisation}"

    @property
    def can_manage(self):
        return self.role in MANAGING_ROLES
