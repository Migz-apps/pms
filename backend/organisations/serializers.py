from django.contrib.auth import get_user_model
from django.utils.translation import gettext_lazy as _
from rest_framework import serializers

from countries.models import Country
from countries.phone import normalize_phone
from organisations.models import Membership, Organisation


class OrganisationSerializer(serializers.ModelSerializer):
    country = serializers.SlugRelatedField(slug_field="code", queryset=Country.objects.all())
    # The caller's own role, annotated by the view.
    role = serializers.CharField(source="my_role", read_only=True)

    class Meta:
        model = Organisation
        fields = ("id", "name", "country", "role", "created_at", "updated_at")

    def validate_country(self, country):
        if self.instance is not None and country != self.instance.country:
            raise serializers.ValidationError(
                _("The country cannot change after creation."), code="immutable"
            )
        return country


class MembershipSerializer(serializers.ModelSerializer):
    organisation = serializers.PrimaryKeyRelatedField(read_only=True)
    user = serializers.PrimaryKeyRelatedField(read_only=True)
    phone = serializers.CharField(source="user.phone", read_only=True)
    email = serializers.EmailField(source="user.email", read_only=True)
    full_name = serializers.CharField(source="user.full_name", read_only=True)

    class Meta:
        model = Membership
        fields = (
            "id",
            "organisation",
            "user",
            "phone",
            "email",
            "full_name",
            "role",
            "created_at",
            "updated_at",
        )


class MembershipCreateSerializer(serializers.ModelSerializer):
    """Adds an existing account to the organisation. Invitations replace this in step 13."""

    identifier = serializers.CharField(
        write_only=True, help_text="Phone number or email of an existing account."
    )

    class Meta:
        model = Membership
        fields = ("identifier", "role")

    def validate_identifier(self, identifier):
        user_model = get_user_model()
        if "@" not in identifier:
            identifier = normalize_phone(identifier)
        try:
            return user_model.objects.get_by_phone_or_email(identifier)
        except user_model.DoesNotExist:
            raise serializers.ValidationError(
                _("No account uses this phone number or email."), code="user_not_found"
            ) from None

    def validate(self, attrs):
        organisation = self.context["organisation"]
        if Membership.objects.filter(organisation=organisation, user=attrs["identifier"]).exists():
            raise serializers.ValidationError(
                {"identifier": _("This person is already a member.")}, code="already_member"
            )
        attrs["user"] = attrs.pop("identifier")
        return attrs

    def to_representation(self, instance):
        return MembershipSerializer(instance, context=self.context).data
