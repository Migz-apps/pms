from django.utils.translation import gettext_lazy as _
from rest_framework.exceptions import ValidationError
from rest_framework.permissions import AllowAny
from rest_framework.response import Response
from rest_framework.views import APIView

from notifications.delivery import confirm_received
from sync.pull import pull
from sync.push import push
from sync.serializers import PushSerializer


class SyncPullView(APIView):
    """GET ?cursor=<cursor from the previous pull, 0 the first time>.

    Open to signed-out callers, who receive public data only (see sync.pull).
    """

    permission_classes = (AllowAny,)

    def get(self, request):
        cursor = request.query_params.get("cursor", "0")
        if not cursor.isdigit():
            raise ValidationError(
                {"cursor": _("Use the cursor from the previous pull.")}, code="invalid_cursor"
            )
        if request.user.is_authenticated and int(cursor):
            # This cursor came from the previous pull: what it covered reached the phone.
            confirm_received(request.user, int(cursor))
        return Response(pull(request, int(cursor)))


class SyncPushView(APIView):
    def post(self, request):
        serializer = PushSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        data = serializer.validated_data
        return Response({"results": push(request, data["sent_at"], data["mutations"])})
