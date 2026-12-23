"""Photos of the work on a task. They go through the same checks as property photos
(re-encoded, without metadata such as the GPS position); adding or removing one needs a
connection."""

from django.db import transaction
from django.utils.translation import gettext_lazy as _
from rest_framework.exceptions import PermissionDenied, ValidationError

from properties import photos
from tasks import audit, services, workflow
from tasks.models import Status, TaskPhoto

MAX_PHOTOS = 5


def _not_allowed():
    return PermissionDenied(_("You cannot do this on this task."), code="task_action_not_allowed")


def _check_open(task):
    if task.status != Status.OPEN:
        raise ValidationError(
            {"photo": [_("This task is closed: its photos can no longer change.")]},
            code="task_closed",
        )


def add(request, task, upload, *, actor=None):
    """Adds a photo to `task`: whoever it is given to, and owners and managers, while it is
    open."""
    processed = photos.process(upload)
    with transaction.atomic():
        # Locks the task, so two uploads at once cannot pass the limit.
        task = services.locked(task)
        if not workflow.roles_of(task, request.user, actor):
            raise _not_allowed()
        _check_open(task)
        count = TaskPhoto.objects.filter(task=task).count()
        if count >= MAX_PHOTOS:
            raise ValidationError(
                {"photo": [_("Add at most %(count)s photos here.") % {"count": MAX_PHOTOS}]},
                code="too_many_photos",
            )
        photo = TaskPhoto(
            organisation_id=task.organisation_id,
            task=task,
            uploaded_by=request.user,
            width=processed.width,
            height=processed.height,
            position=count,
        )
        photo.image.save("photo.jpg", processed.image, save=False)
        photo.thumbnail.save("photo.jpg", processed.thumbnail, save=False)
        files = [photo.image.name, photo.thumbnail.name]
        try:
            photo.save()
            audit.photo(request, photo, added=True)
            services.notify(request, photo)
        except Exception:
            photos.remove_files(files)
            raise
    return photo


@transaction.atomic
def delete(request, photo, *, actor=None):
    """Whoever added a photo removes it, as do owners and managers, while the task is open."""
    task = services.locked(photo.task)
    is_manager = workflow.MANAGER in workflow.roles_of(task, request.user, actor)
    if not is_manager and photo.uploaded_by_id != request.user.pk:
        raise _not_allowed()
    _check_open(task)
    files = [photo.image.name, photo.thumbnail.name]
    audit.photo(request, photo, added=False)
    photo.delete()
    transaction.on_commit(lambda: photos.remove_files(files))
