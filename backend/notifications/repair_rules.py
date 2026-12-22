"""Who hears about repairs (the table agreed in step 12): every action notifies, and nobody
hears about their own. Each person hears once, worded for how they relate to the repair:
as its tenant, as the one fixing it ("worker"), as the one it was taken from ("previous"),
as whoever reported it ("reporter"), or as an owner or manager ("manager")."""

from django.core.exceptions import ValidationError
from django.utils import timezone

from maintenance.models import RepairPhoto, RepairRequest, RepairUpdate, Status
from notifications.kinds import Kind
from notifications.services import notify
from notifications.values import about_repair
from organisations.services import managers_of
from sync.models import ChangeEvent

Step = RepairUpdate.Kind
TENANT, WORKER, PREVIOUS, REPORTER, MANAGER = "tenant", "worker", "previous", "reporter", "manager"
EVERYONE = (TENANT, WORKER, REPORTER, MANAGER)

KIND_OF = {
    Step.REPORTED: Kind.REPAIR_REPORTED,
    Step.CHANGED: Kind.REPAIR_CHANGED,
    Step.ASSIGNED: Kind.REPAIR_ASSIGNED,
    Step.STARTED: Kind.REPAIR_STARTED,
    Step.DONE: Kind.REPAIR_DONE,
    Step.CONFIRMED: Kind.REPAIR_CONFIRMED,
    Step.NOT_FIXED: Kind.REPAIR_NOT_FIXED,
    Step.CANCELLED: Kind.REPAIR_CANCELLED,
    Step.NOTE: Kind.REPAIR_NOTE,
}

# Who hears about each step. When one person is several of these, the first one listed
# chooses the wording.
AUDIENCES = {
    Step.REPORTED: (TENANT, MANAGER),
    Step.CHANGED: (TENANT, WORKER),
    Step.ASSIGNED: (TENANT, WORKER, PREVIOUS),
    Step.STARTED: (TENANT, REPORTER, MANAGER),
    Step.DONE: (TENANT, REPORTER, MANAGER),
    Step.CONFIRMED: (WORKER, MANAGER),
    Step.NOT_FIXED: (WORKER, MANAGER),
    Step.CANCELLED: EVERYONE,
    Step.NOTE: EVERYONE,
}


def _people(repair, previous=None):
    return {
        TENANT: [repair.lease.tenant.user_id if repair.lease_id else None],
        WORKER: [repair.assignee_id],
        PREVIOUS: [previous],
        REPORTER: [repair.reported_by_id],
        MANAGER: managers_of(repair.organisation_id),
    }


def _chosen(groups, people, others):
    """{person: audience} for everyone told, each once."""
    chosen = {}
    for group in groups:
        for person in people[group]:
            if person is not None and person in others and person not in chosen:
                chosen[person] = group
    return chosen


def _send(event, repair, kind, chosen, values, key=""):
    by_audience = {}
    for person, audience in chosen.items():
        by_audience.setdefault(audience, []).append(person)
    for audience, people in by_audience.items():
        notify(
            people,
            kind,
            {**about_repair(repair), **values, "audience": audience},
            organisation_id=repair.organisation_id,
            target=("repair_requests", repair.pk),
            event=event,
            key=key,
        )


def _previous_assignee(update):
    earlier = (
        RepairUpdate.objects.filter(repair_id=update.repair_id, kind=Step.ASSIGNED)
        .exclude(pk=update.pk)
        .order_by("-created_at")
        .first()
    )
    if earlier is None or earlier.assignee_id == update.assignee_id:
        return None
    return earlier.assignee_id


def _values(update):
    values = {"by_name": update.by.full_name}
    if update.note:
        values["note"] = update.note
    if update.kind == Step.ASSIGNED:
        values["assignee_name"] = (
            update.assignee.full_name if update.assignee_id else update.worker_name
        )
    if update.kind == Step.CONFIRMED and update.rating is not None:
        values["rating"] = update.rating
    if update.kind == Step.CHANGED:
        values["fields"] = sorted(update.changes)
    return values


def on_update(event, update, others):
    """A step of a repair's history (registered in notifications.rules)."""
    if event.kind != ChangeEvent.Kind.CREATED:
        return
    repair = update.repair
    previous = _previous_assignee(update) if update.kind == Step.ASSIGNED else None
    chosen = _chosen(AUDIENCES[update.kind], _people(repair, previous), others)
    _send(event, repair, KIND_OF[update.kind], chosen, _values(update))


def _covered(photo):
    """Photos another notification already announces: those the reporter adds to a repair
    still waiting (the report), and those added by whoever marked it done (the done step)."""
    repair = photo.repair
    if photo.stage == RepairPhoto.Stage.REPORTED:
        return repair.status == Status.REPORTED and photo.uploaded_by_id == repair.reported_by_id
    if repair.status != Status.DONE:
        return False
    done = repair.updates.filter(kind=Step.DONE).order_by("-created_at").first()
    return done is not None and done.by_id == photo.uploaded_by_id


def on_photo(event, photo, others):
    """A new photo: one notification a day per person adding them, not one per photo."""
    if event.kind != ChangeEvent.Kind.CREATED or _covered(photo):
        return
    repair = photo.repair
    chosen = _chosen(EVERYONE, _people(repair), others)
    key = f"repair-photos:{repair.pk}:{photo.stage}:{photo.uploaded_by_id}:{timezone.localdate()}"
    values = {"by_name": photo.uploaded_by.full_name, "photos": photo.stage}
    _send(event, repair, Kind.REPAIR_NOTE, chosen, values, key)


def action_refused(user, mutation):
    """Tells whoever made an action offline that the server refused it, with what they wrote
    and where the repair stands now: nothing of the action was kept, and the phone has
    already replaced it with the server's version."""
    typed = {name: change.get("value") for name, change in mutation["fields"].items()}
    try:
        repair = (
            RepairRequest.objects.filter(
                pk=typed.get("repair"), organisation__memberships__user=user
            )
            .select_related("building", "unit", "organisation")
            .first()
        )
    except ValidationError:
        # A repair the server never received: there is nothing to point to.
        return
    if repair is None:
        return
    values = {
        "action": typed.get("kind") or "",
        "note": typed.get("note") or "",
        "status": repair.status,
    }
    notify(
        [user.pk],
        Kind.REPAIR_ACTION_REFUSED,
        {**about_repair(repair), **values},
        organisation_id=repair.organisation_id,
        target=("repair_requests", repair.pk),
        key=f"refused:{mutation['id']}",
    )
