from django.utils.translation import gettext_lazy as _
from rest_framework import serializers

from countries.models import Country
from organisations.models import BuildingAssignment, Membership, Organisation
from properties.models import Building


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
            "job_title",
            "created_at",
            "updated_at",
        )


class BuildingAssignmentSerializer(serializers.ModelSerializer):
    organisation = serializers.PrimaryKeyRelatedField(read_only=True)

    class Meta:
        model = BuildingAssignment
        fields = ("id", "organisation", "membership", "building", "created_at", "updated_at")


class MembershipBuildingsSerializer(serializers.Serializer):
    """The buildings a staff member works in, all of them at once."""

    buildings = serializers.PrimaryKeyRelatedField(many=True, queryset=Building.objects.none())

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        organisation = self.context["organisation"]
        self.fields["buildings"].child_relation.queryset = Building.objects.filter(
            organisation=organisation
        )
