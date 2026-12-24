from rest_framework import serializers

from accounts.senders import masked
from console.models import PlatformRole
from console.permissions import member_of
from console.roles import ROLE_PERMISSIONS

PASSWORD_MAX = 128


def contact_of(user):
    """The account's phone number or email, mostly hidden: +250*******456."""
    contact = user.phone or user.email
    return masked(contact) if contact else ""


class PasswordStepSerializer(serializers.Serializer):
    identifier = serializers.CharField(max_length=254)
    password = serializers.CharField(max_length=PASSWORD_MAX, trim_whitespace=False)


class CodeStepSerializer(serializers.Serializer):
    challenge = serializers.CharField(max_length=64)
    code = serializers.CharField(max_length=12)


class SetupCodeSerializer(serializers.Serializer):
    identifier = serializers.CharField(max_length=254)


class ChoosePasswordSerializer(CodeStepSerializer):
    password = serializers.CharField(max_length=PASSWORD_MAX, trim_whitespace=False)


class ChangePasswordSerializer(serializers.Serializer):
    current_password = serializers.CharField(max_length=PASSWORD_MAX, trim_whitespace=False)
    new_password = serializers.CharField(max_length=PASSWORD_MAX, trim_whitespace=False)


def me(user):
    member = member_of(user)
    return {
        "id": str(user.pk),
        "full_name": user.full_name,
        "contact": contact_of(user),
        "role": member.role,
        "is_founding_owner": member.is_founding_owner,
        "permissions": sorted(ROLE_PERMISSIONS[member.role]),
    }


class MemberSerializer(serializers.Serializer):
    id = serializers.UUIDField(read_only=True)
    full_name = serializers.CharField(source="user.full_name", read_only=True)
    contact = serializers.SerializerMethodField()
    role = serializers.CharField(read_only=True)
    is_founding_owner = serializers.BooleanField(read_only=True)
    has_password = serializers.SerializerMethodField()
    last_signed_in_at = serializers.DateTimeField(source="user.last_login", read_only=True)
    added_at = serializers.DateTimeField(source="created_at", read_only=True)

    def get_contact(self, member):
        return contact_of(member.user)

    def get_has_password(self, member):
        return member.user.has_usable_password()


class AddMemberSerializer(serializers.Serializer):
    full_name = serializers.CharField(max_length=150)
    identifier = serializers.CharField(max_length=254)
    role = serializers.ChoiceField(choices=PlatformRole.choices)


class RoleSerializer(serializers.Serializer):
    role = serializers.ChoiceField(choices=PlatformRole.choices)
