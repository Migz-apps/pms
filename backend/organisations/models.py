from django.conf import settings
from django.db import models

from core.models import BaseModel
from countries.models import Country
from organisations.roles import Permission, Role, role_can
from sync.models import SyncTrackedModel


class Organisation(SyncTrackedModel, BaseModel):
    """A landlord, agency or company. A single landlord is an organisation with one member."""

    name = models.CharField(max_length=150)
    # Fixed after creation: it decides the currency and rules of everything the organisation owns.
    country = models.ForeignKey(Country, on_delete=models.PROTECT, related_name="organisations")
    # Set when its last member deleted their account. Records stay for money and audit.
    closed_at = models.DateTimeField(null=True, blank=True)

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
        return role_can(self.role, Permission.MANAGE_ORGANISATION)

    def can(self, permission):
        return role_can(self.role, permission)


class LandlordApplication(BaseModel):
    """A request to use the landlord portal. The platform team approves it, which creates
    the landlord's organisation; the team can also register a landlord directly."""

    class Status(models.TextChoices):
        PENDING = "pending", "Waiting for review"
        APPROVED = "approved", "Approved"
        REJECTED = "rejected", "Rejected"
        WITHDRAWN = "withdrawn", "Withdrawn"

    class Source(models.TextChoices):
        APP = "app", "Requested in the app"
        ADMIN = "admin", "Registered by the platform team"

    user = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.PROTECT, related_name="landlord_applications"
    )
    organisation_name = models.CharField(max_length=150)
    unit_count = models.PositiveIntegerField(help_text="About how many units they manage.")
    area = models.CharField(max_length=150, help_text="Where their properties are.")
    status = models.CharField(max_length=16, choices=Status.choices, default=Status.PENDING)
    source = models.CharField(max_length=8, choices=Source.choices, default=Source.APP)
    rejection_reason = models.TextField(blank=True, help_text="Shown to the applicant.")
    reviewed_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.PROTECT,
        null=True,
        blank=True,
        related_name="+",
    )
    reviewed_at = models.DateTimeField(null=True, blank=True)
    # The organisation created on approval.
    organisation = models.ForeignKey(
        Organisation, on_delete=models.PROTECT, null=True, blank=True, related_name="+"
    )

    class Meta:
        constraints = (
            models.UniqueConstraint(
                fields=("user",),
                condition=models.Q(status="pending"),
                name="landlord_application_one_pending",
            ),
        )

    def __str__(self):
        return f"{self.organisation_name} ({self.get_status_display()})"


class TenantRequest(BaseModel):
    """Someone renting from a landlord asks to join their organisation as a tenant; an
    owner or manager accepts or declines. Online only: not kept on phones."""

    class Status(models.TextChoices):
        PENDING = "pending", "Waiting for the landlord"
        ACCEPTED = "accepted", "Accepted"
        DECLINED = "declined", "Declined"
        WITHDRAWN = "withdrawn", "Withdrawn"

    user = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.PROTECT, related_name="tenant_requests"
    )
    organisation = models.ForeignKey(
        Organisation, on_delete=models.CASCADE, related_name="tenant_requests"
    )
    message = models.CharField(max_length=300, blank=True, help_text="Which place they rent.")
    status = models.CharField(max_length=16, choices=Status.choices, default=Status.PENDING)
    decided_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.PROTECT,
        null=True,
        blank=True,
        related_name="+",
    )
    decided_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        constraints = (
            # One open or accepted request per person and organisation.
            models.UniqueConstraint(
                fields=("user", "organisation"),
                condition=models.Q(status__in=("pending", "accepted")),
                name="tenant_request_one_active",
            ),
        )

    def __str__(self):
        return f"{self.user} → {self.organisation} ({self.get_status_display()})"
