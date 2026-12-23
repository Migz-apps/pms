"""Who hears about tasks (agreed in step 13): whoever a task is given to hears that it is
given, changed, reopened or cancelled; who gave it and the owners and managers hear that it
is done. Nobody hears about their own action. Reminders: the person it is given to on the
due day, then once more with who gave it when it becomes overdue."""

from datetime import timedelta

from notifications.kinds import Kind
from notifications.services import notify
from notifications.values import repair_place_of
from organisations.services import managers_of
from sync.models import ChangeEvent
from tasks.models import Status, Task, TaskUpdate

Step = TaskUpdate.Kind

KIND_OF = {
    Step.CREATED: Kind.TASK_ASSIGNED,
    Step.CHANGED: Kind.TASK_CHANGED,
    Step.DONE: Kind.TASK_DONE,
    Step.REOPENED: Kind.TASK_REOPENED,
    Step.CANCELLED: Kind.TASK_CANCELLED,
}

# A missed day of reminders is caught up for this long; older overdue tasks stay quiet.
CATCH_UP = timedelta(days=7)


def about_task(task):
    return {
        "task": str(task.pk),
        "title": task.title,
        "place": repair_place_of(task),
        "organisation_name": task.organisation.name,
    }


def _send(people, kind, task, values, *, event=None, key=""):
    notify(
        people,
        kind,
        {**about_task(task), **values},
        organisation_id=task.organisation_id,
        target=("tasks", task.pk),
        event=event,
        key=key,
    )


def on_update(event, update, others):
    """A step of a task's history (registered in notifications.rules)."""
    if event.kind != ChangeEvent.Kind.CREATED:
        return
    task = update.task
    kind = KIND_OF[update.kind]
    if update.kind == Step.DONE:
        people = [task.created_by_id, *managers_of(task.organisation_id)]
    else:
        people = [task.assignee_id]
        if update.kind == Step.CHANGED and "assignee" in update.changes:
            # Given to someone else: for them, it is a new task.
            kind = Kind.TASK_ASSIGNED
    values = {"by_name": update.by.full_name}
    if update.note:
        values["note"] = update.note
    if update.kind == Step.CHANGED:
        values["fields"] = sorted(update.changes)
    _send([pk for pk in dict.fromkeys(people) if pk in others], kind, task, values, event=event)


def remind(today):
    """The reminders due `today`; sent again, nothing is sent twice. Returns how many."""
    tasks = Task.objects.filter(status=Status.OPEN).select_related(
        "building", "unit", "organisation"
    )
    made = 0
    for task in tasks.filter(due_on=today):
        made += len(_due(task, Kind.TASK_DUE, [task.assignee_id], f"task-due:{task.pk}"))
    for task in tasks.filter(due_on__lt=today, due_on__gte=today - CATCH_UP):
        people = [task.assignee_id, task.created_by_id]
        made += len(_due(task, Kind.TASK_OVERDUE, people, f"task-overdue:{task.pk}"))
    return made


def _due(task, kind, people, key):
    return notify(
        list(dict.fromkeys(people)),
        kind,
        {**about_task(task), "due_on": task.due_on.isoformat()},
        organisation_id=task.organisation_id,
        target=("tasks", task.pk),
        key=key,
    )
