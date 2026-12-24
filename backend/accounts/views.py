from django.utils import timezone
from rest_framework import generics, mixins, status, viewsets
from rest_framework.decorators import action
from rest_framework.exceptions import NotFound
from rest_framework.permissions import AllowAny
from rest_framework.response import Response
from rest_framework.views import APIView

from accounts import codes, deletion, services
from accounts.models import DeviceToken, SignInCode
from accounts.serializers import (
    AccountSerializer,
    AppVersionSerializer,
    CodeCheckSerializer,
    CodeRequestSerializer,
    DeviceSerializer,
    PushSettingsSerializer,
    SignInSerializer,
)
from console import versions

CODE_PURPOSE = SignInCode.Purpose


def code_sent(challenge):
    return Response(
        {
            "challenge": str(challenge.pk),
            "expires_in": int(codes.CODE_LIFETIME.total_seconds()),
            "resend_after": int(codes.RESEND_AFTER.total_seconds()),
        },
        status=status.HTTP_202_ACCEPTED,
    )


class RequestCodeView(APIView):
    """POST {identifier}: sends a sign-in code. The same answer for every phone or email,
    whether or not an account uses it: signing up and signing in are one flow."""

    authentication_classes = ()
    permission_classes = (AllowAny,)

    def post(self, request):
        serializer = CodeRequestSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        challenge = codes.request_code(
            request, serializer.validated_data["identifier"], CODE_PURPOSE.SIGN_IN
        )
        return code_sent(challenge)


class SignInView(APIView):
    """POST {challenge, code, device_name?, language?}: returns this device's token."""

    authentication_classes = ()
    permission_classes = (AllowAny,)

    def post(self, request):
        serializer = SignInSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        data = serializer.validated_data
        challenge = codes.check_code(data["challenge"], data["code"], CODE_PURPOSE.SIGN_IN)
        user, token, created = services.sign_in(
            request, challenge, data.get("device_name", ""), data.get("language")
        )
        return Response(
            {"token": token, "created": created, "account": AccountSerializer(user).data},
            status=status.HTTP_201_CREATED if created else status.HTTP_200_OK,
        )


class SignOutView(APIView):
    """POST: signs this device out (its token stops working)."""

    allowed_for_old_apps = True

    def post(self, request):
        services.sign_out_device(request, request.auth)
        return Response(status=status.HTTP_204_NO_CONTENT)


class DeviceViewSet(mixins.ListModelMixin, mixins.DestroyModelMixin, viewsets.GenericViewSet):
    """The caller's signed-in devices; deleting one signs it out. Open to apps older than the
    minimum version, which must still be able to say their version."""

    serializer_class = DeviceSerializer
    lookup_field = "device_id"
    pagination_class = None
    allowed_for_old_apps = True

    def get_queryset(self):
        return self.request.user.auth_token_set.order_by("-created")

    def perform_destroy(self, instance):
        services.sign_out_device(self.request, instance)

    @action(detail=False, methods=["put"], url_path="current/push")
    def push(self, request):
        """PUT {address, notifications_on, essential_on}: this device's push address and
        whether notifications are allowed on it. Signing the device out forgets them."""
        if not isinstance(request.auth, DeviceToken):
            raise NotFound(code="device_not_found")
        serializer = PushSettingsSerializer(request.auth, data=request.data)
        serializer.is_valid(raise_exception=True)
        device = serializer.save(push_updated_at=timezone.now())
        if device.push_address:
            # One phone, one account: another account's pushes must never reach it.
            DeviceToken.objects.filter(push_address=device.push_address).exclude(
                pk=device.pk
            ).update(push_address="")
        return Response(serializer.data)

    @action(detail=False, methods=["put"], url_path="current/app")
    def app(self, request):
        """PUT {platform, version, build}: the app's version on this device, sent when it
        changes and at least weekly. Answers whether the app must be updated."""
        if not isinstance(request.auth, DeviceToken):
            raise NotFound(code="device_not_found")
        serializer = AppVersionSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        device = request.auth
        device.app_platform = serializer.validated_data["platform"]
        device.app_version = serializer.validated_data["version"]
        device.app_build = serializer.validated_data["build"]
        device.app_reported_at = timezone.now()
        device.save(update_fields=("app_platform", "app_version", "app_build", "app_reported_at"))
        return Response({"update_required": versions.is_below_minimum(device)})


class AccountView(generics.RetrieveUpdateAPIView):
    """The caller's own account: name and language can be changed here."""

    serializer_class = AccountSerializer
    http_method_names = ("get", "patch", "head", "options")

    def get_object(self):
        return self.request.user

    def perform_update(self, serializer):
        services.update_profile(self.request, serializer)


class RequestContactCodeView(APIView):
    """POST {identifier}: sends a code to a new phone or email for this account."""

    def post(self, request):
        serializer = CodeRequestSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        challenge = codes.request_code(
            request,
            serializer.validated_data["identifier"],
            CODE_PURPOSE.CHANGE_CONTACT,
            user=request.user,
        )
        return code_sent(challenge)


class ChangeContactView(APIView):
    """POST {challenge, code}: the new phone or email replaces the old one."""

    def post(self, request):
        serializer = CodeCheckSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        data = serializer.validated_data
        challenge = codes.check_code(
            data["challenge"], data["code"], CODE_PURPOSE.CHANGE_CONTACT, user=request.user
        )
        user = services.change_contact(request, challenge)
        return Response(AccountSerializer(user).data)


class DeletionView(APIView):
    """POST: asks for the account to be deleted. Every device is signed out at once; the
    account is erased after the grace period unless the person signs in again."""

    def post(self, request):
        user = deletion.request_deletion(request)
        return Response(
            {
                "deletion_requested_at": user.deletion_requested_at,
                "erased_after": user.deletion_requested_at + deletion.GRACE_PERIOD,
            },
            status=status.HTTP_202_ACCEPTED,
        )
