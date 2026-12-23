from django.core.validators import validate_email
from django.utils.translation import gettext_lazy as _
from rest_framework import serializers

from countries.phone import normalize_phone
from organisations.models import MemberInvitation, Role
from properties.models import Building


class MemberInvitationSerializer(serializers.ModelSerializer):
    """For owners and managers. The contact is a phone number (as people type it) or an
    email; buildings only for staff."""

    buildings = serializers.PrimaryKeyRelatedField(
        many=True, required=False, queryset=Building.objects.none()
    )
    status = serializers.SerializerMethodField()
    invited_by_name = serializers.CharField(source="created_by.full_name", read_only=True)

    class Meta:
        model = MemberInvitation
        fields = (
            "id",
            "contact",
            "role",
            "job_title",
            "buildings",
            "status",
            "invited_by_name",
            "expires_at",
            "created_at",
        )
        read_only_fields = ("expires_at", "created_at")

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        organisation = self.context.get("organisation")
        if organisation is not None:
            self.fields["buildings"].child_relation.queryset = Building.objects.filter(
                organisation=organisation
            )

    def get_status(self, invitation):
        if invitation.declined_at is not None:
            return "declined"
        if invitation.expires_at <= self.context["now"]:
            return "expired"
        return "pending"

    def validate_contact(self, contact):
        contact = contact.strip()
        if "@" in contact:
            validate_email(contact)
            return contact.lower()
        return normalize_phone(contact, self.context["organisation"].country)

    def validate(self, attrs):
        if attrs.get("buildings") and attrs["role"] != Role.STAFF:
            raise serializers.ValidationError(
                {"buildings": _("Only staff work in chosen buildings.")}, code="not_staff"
            )
        return attrs


class MyInvitationSerializer(serializers.ModelSerializer):
    """For the person invited: who invites them, and as what. Never the contact."""

    organisation_name = serializers.CharField(source="organisation.name", read_only=True)
    invited_by_name = serializers.CharField(source="created_by.full_name", read_only=True)

    class Meta:
        model = MemberInvitation
        fields = (
            "id",
            "organisation",
            "organisation_name",
            "role",
            "job_title",
            "invited_by_name",
            "expires_at",
        )
        read_only_fields = fields
