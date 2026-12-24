from django.shortcuts import get_object_or_404
from rest_framework import status
from rest_framework.response import Response

from console import team
from console.models import PlatformMember
from console.permissions import ConsoleView, IsFoundingOwner, IsPlatformStaff
from console.serializers import AddMemberSerializer, MemberSerializer, RoleSerializer


class FoundingOwnerChanges(ConsoleView):
    """Every member sees the team; only the founding owner changes it."""

    def get_permissions(self):
        if self.request.method == "GET":
            return (IsPlatformStaff(),)
        return (IsPlatformStaff(), IsFoundingOwner())


class TeamView(FoundingOwnerChanges):
    """GET: the platform team, oldest first. POST {full_name, identifier, role}: adds an
    account (made when the phone number or email is new)."""

    def get(self, request):
        return Response(MemberSerializer(team.team(), many=True).data)

    def post(self, request):
        serializer = AddMemberSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        member = team.add(request, **serializer.validated_data)
        return Response(MemberSerializer(member).data, status=status.HTTP_201_CREATED)


class MemberView(FoundingOwnerChanges):
    """PATCH {role}: changes a member's role. DELETE: removes them from the team."""

    def member(self, pk):
        return get_object_or_404(PlatformMember.objects.select_related("user"), pk=pk)

    def patch(self, request, pk):
        serializer = RoleSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        member = team.change_role(request, self.member(pk), serializer.validated_data["role"])
        return Response(MemberSerializer(member).data)

    def delete(self, request, pk):
        team.remove(request, self.member(pk))
        return Response(status=status.HTTP_204_NO_CONTENT)


class ResetSignInView(FoundingOwnerChanges):
    """POST: the member's sessions end and they choose a new password at the next sign-in."""

    def post(self, request, pk):
        member = get_object_or_404(PlatformMember.objects.select_related("user"), pk=pk)
        team.reset_sign_in(request, member)
        return Response(status=status.HTTP_204_NO_CONTENT)
