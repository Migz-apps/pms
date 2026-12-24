"""The audit log viewer: every sensitive action, newest first, filtered by what happened, who
acted, which organisation, which record, and when. People and organisations are named in two
queries for the whole page (the log keeps plain IDs)."""

from datetime import datetime, time, timedelta

from django.utils import timezone
from rest_framework import serializers
from rest_framework.response import Response

from accounts.models import User
from audit import actions
from audit.models import AuditEvent
from console.permissions import ConsoleListView, ConsoleView
from organisations.models import Organisation

ACTION_NAMES = sorted(value for name, value in vars(actions).items() if name.isupper())


class FiltersSerializer(serializers.Serializer):
    action = serializers.CharField(max_length=64, required=False)
    actor = serializers.UUIDField(required=False)
    organisation = serializers.UUIDField(required=False)
    target_type = serializers.CharField(max_length=64, required=False)
    target_id = serializers.CharField(max_length=64, required=False)
    # Kigali days, both included.
    on_or_after = serializers.DateField(required=False)
    on_or_before = serializers.DateField(required=False)


def _day_start(day):
    return timezone.make_aware(datetime.combine(day, time.min))


class AuditEventsView(ConsoleListView):
    """GET ?action=&actor=&organisation=&target_type=&target_id=&on_or_after=&on_or_before=
    (an action ending in "." matches every action of that record, such as "payment.")."""

    def get_queryset(self, filters):
        events = AuditEvent.objects.all()
        action = filters.get("action")
        if action:
            events = (
                events.filter(action__startswith=action)
                if action.endswith(".")
                else events.filter(action=action)
            )
        for name, field in (
            ("actor", "actor_id"),
            ("organisation", "organisation_id"),
            ("target_type", "target_type"),
            ("target_id", "target_id"),
        ):
            if name in filters:
                events = events.filter(**{field: filters[name]})
        if "on_or_after" in filters:
            events = events.filter(occurred_at__gte=_day_start(filters["on_or_after"]))
        if "on_or_before" in filters:
            end = _day_start(filters["on_or_before"]) + timedelta(days=1)
            events = events.filter(occurred_at__lt=end)
        return events

    def get(self, request):
        filters = FiltersSerializer(data=request.query_params)
        filters.is_valid(raise_exception=True)
        page = self.paginate_queryset(self.get_queryset(filters.validated_data))
        people = _names(User, {e.actor_id for e in page} | _money_people(page), "full_name")
        places = _names(Organisation, {e.organisation_id for e in page}, "name")
        return self.get_paginated_response([_event(e, people, places) for e in page])


class AuditActionsView(ConsoleView):
    """GET: every action name the log can hold, for the filter."""

    def get(self, request):
        return Response(ACTION_NAMES)


def _money_people(events):
    return {e.payer_id for e in events} | {e.receiver_id for e in events}


def _names(model, ids, field):
    ids = ids - {None}
    return dict(model.objects.filter(pk__in=ids).values_list("pk", field)) if ids else {}


def _person(user_id, people):
    if user_id is None:
        return None
    return {"id": str(user_id), "full_name": people.get(user_id, "")}


def _event(event, people, places):
    return {
        "id": str(event.pk),
        "occurred_at": event.occurred_at,
        "action": event.action,
        "actor": _person(event.actor_id, people),
        "organisation": (
            {"id": str(event.organisation_id), "name": places.get(event.organisation_id, "")}
            if event.organisation_id
            else None
        ),
        "target_type": event.target_type,
        "target_id": event.target_id,
        "changes": event.changes,
        "amount": event.amount.as_api() if event.amount is not None else None,
        "payer": _person(event.payer_id, people),
        "receiver": _person(event.receiver_id, people),
        "payment_reference": event.payment_reference,
        "payment_status": event.payment_status,
        "request_id": event.request_id,
        "ip_address": event.ip_address,
    }
