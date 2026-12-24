from rest_framework import serializers, status
from rest_framework.permissions import AllowAny
from rest_framework.response import Response
from rest_framework.throttling import SimpleRateThrottle
from rest_framework.views import APIView

from monitoring import errors
from monitoring.context import user_id_of
from monitoring.models import Source
from monitoring.occurrences import app_occurrence

REPORTS_PER_REQUEST = 20
# What a report may carry; longer texts are refused rather than stored cut.
MESSAGE_MAX = 10_000
STACK_MAX = 50_000


class AppErrorThrottle(SimpleRateThrottle):
    """Per person, or per address when signed out: enough for a bad day, not for a flood."""

    rate = "120/hour"

    def get_cache_key(self, request, view):
        who = request.user.pk if request.user.is_authenticated else self.get_ident(request)
        return f"app_errors:{who}"


class ReportSerializer(serializers.Serializer):
    platform = serializers.ChoiceField(
        choices=[source for source in Source.values if source != Source.SERVER]
    )
    app_version = serializers.CharField(max_length=32, required=False, allow_blank=True)
    app_build = serializers.IntegerField(min_value=0, required=False, allow_null=True)
    kind = serializers.CharField(max_length=200)
    message = serializers.CharField(max_length=MESSAGE_MAX, required=False, allow_blank=True)
    stack = serializers.CharField(max_length=STACK_MAX, required=False, allow_blank=True)
    occurred_at = serializers.DateTimeField()


class ReportsSerializer(serializers.Serializer):
    reports = ReportSerializer(many=True, allow_empty=False, max_length=REPORTS_PER_REQUEST)


class AppErrorView(APIView):
    """POST {reports: [...]}: errors and crashes the phone app or the console met, sent once a
    connection allows, signed in or not. Recorded with the person when signed in; phone
    numbers and emails are removed before anything is stored."""

    permission_classes = (AllowAny,)
    throttle_classes = (AppErrorThrottle,)
    # An app too old to be used must still be able to report its errors.
    allowed_for_old_apps = True

    def post(self, request):
        serializer = ReportsSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        reports = serializer.validated_data["reports"]
        for report in reports:
            errors.record(app_occurrence(report, user_id=user_id_of(request)))
        return Response({"received": len(reports)}, status=status.HTTP_202_ACCEPTED)
