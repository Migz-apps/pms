"""Task reminders: on the due day for the person it is given to, then once when it becomes
overdue for them and whoever gave it; never twice, never for closed tasks."""

import datetime

import pytest
from django.core.management import call_command

from billing import dates
from notifications.kinds import Kind
from notifications.models import Notification
from tasks.models import Status, Task

DUE = datetime.date(2027, 1, 8)


def run_on(day, monkeypatch):
    monkeypatch.setattr(dates, "today", lambda: day)
    call_command("send_reminders")


def kinds_for(person):
    return list(
        Notification.objects.filter(recipient=person)
        .exclude(kind=Kind.TASK_ASSIGNED)
        .values_list("kind", flat=True)
    )


@pytest.mark.django_db
def test_the_due_day_reminds_the_worker_once(landlord, task, worker, monkeypatch):
    run_on(DUE, monkeypatch)
    run_on(DUE, monkeypatch)

    assert kinds_for(worker) == [Kind.TASK_DUE]
    assert kinds_for(landlord.owner) == []


@pytest.mark.django_db
def test_overdue_tells_the_worker_and_who_gave_it_once(landlord, task, worker, monkeypatch):
    run_on(DUE + datetime.timedelta(days=1), monkeypatch)
    run_on(DUE + datetime.timedelta(days=2), monkeypatch)

    assert kinds_for(worker) == [Kind.TASK_OVERDUE]
    assert kinds_for(landlord.owner) == [Kind.TASK_OVERDUE]


@pytest.mark.django_db
def test_closed_or_long_overdue_tasks_stay_quiet(landlord, task, worker, monkeypatch):
    run_on(DUE + datetime.timedelta(days=30), monkeypatch)
    Task.objects.filter(pk=task.pk).update(status=Status.DONE)
    run_on(DUE, monkeypatch)

    assert kinds_for(worker) == []
