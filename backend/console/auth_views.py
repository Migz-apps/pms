"""Signing in to and out of the console, and the signed-in member's own account.

The steps before the session exists are checked against the CSRF token too (from GET
console/auth/csrf), so another site cannot sign a browser in to an account of its choosing.
"""

from django.contrib.auth import logout
from django.middleware.csrf import get_token
from rest_framework import status
from rest_framework.authentication import SessionAuthentication
from rest_framework.permissions import AllowAny
from rest_framework.response import Response
from rest_framework.views import APIView

from accounts import codes
from accounts.views import code_sent
from audit import actions
from audit.services import record
from console import serializers, signin
from console.permissions import ConsoleView


def signed_in(request, user):
    """The member's account and the CSRF token, which changes when a session starts."""
    return Response({"me": serializers.me(user), "csrf_token": get_token(request)})


class CsrfView(APIView):
    """GET: the CSRF token the console sends back in the X-CSRFToken header."""

    authentication_classes = ()
    permission_classes = (AllowAny,)

    def get(self, request):
        return Response({"csrf_token": get_token(request)})


class SignInStepView(APIView):
    authentication_classes = ()
    permission_classes = (AllowAny,)

    def initial(self, request, *args, **kwargs):
        super().initial(request, *args, **kwargs)
        SessionAuthentication().enforce_csrf(request)

    def valid(self, serializer_class):
        serializer = serializer_class(data=self.request.data)
        serializer.is_valid(raise_exception=True)
        return serializer.validated_data


class PasswordStepView(SignInStepView):
    """POST {identifier, password}: the right password sends a code to that phone or email."""

    def post(self, request):
        data = self.valid(serializers.PasswordStepSerializer)
        return code_sent(signin.send_sign_in_code(request, data["identifier"], data["password"]))


class CodeStepView(SignInStepView):
    """POST {challenge, code}: the right code opens the console session."""

    def post(self, request):
        data = self.valid(serializers.CodeStepSerializer)
        user = signin.sign_in_with_code(request, data["challenge"], data["code"])
        return signed_in(request, user)


class SetupCodeView(SignInStepView):
    """POST {identifier}: a member without a password gets a code to choose one. The answer is
    the same for every phone number and email."""

    def post(self, request):
        data = self.valid(serializers.SetupCodeSerializer)
        challenge = signin.send_setup_code(request, data["identifier"])
        return Response(
            {
                "challenge": str(challenge),
                "expires_in": int(codes.CODE_LIFETIME.total_seconds()),
                "resend_after": int(codes.RESEND_AFTER.total_seconds()),
            },
            status=status.HTTP_202_ACCEPTED,
        )


class ChoosePasswordView(SignInStepView):
    """POST {challenge, code, password}: sets the password and opens the session."""

    def post(self, request):
        data = self.valid(serializers.ChoosePasswordSerializer)
        user = signin.choose_password(request, data["challenge"], data["code"], data["password"])
        return signed_in(request, user)


class SignOutView(ConsoleView):
    def post(self, request):
        record(actions.PLATFORM_SIGNED_OUT, target=request.user, request=request)
        logout(request._request)
        return Response(status=status.HTTP_204_NO_CONTENT)


class MeView(ConsoleView):
    """GET: who is signed in, with their role and what it allows."""

    def get(self, request):
        return signed_in(request, request.user)


class ChangePasswordView(ConsoleView):
    """POST {current_password, new_password}: other sessions of the account end."""

    def post(self, request):
        serializer = serializers.ChangePasswordSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        data = serializer.validated_data
        signin.change_password(request, data["current_password"], data["new_password"])
        return Response(status=status.HTTP_204_NO_CONTENT)
