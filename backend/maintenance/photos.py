"""Photos of a repair: of the problem, and of the work once done. They go through the same
checks as property photos (re-encoded, without metadata such as the GPS position) and are
optional; adding or removing one needs a connection."""

from django.db import transaction
from django.utils.translation import gettext_lazy as _
from rest_framework.exceptions import PermissionDenied, ValidationError

from maintenance import audit, services, workflow
from maintenance.models import RepairPhoto
from properties import photos

MAX_PHOTOS_PER_STAGE = 5

# Who adds photos of each stage, until the repair is confirmed or cancelled.
TAKERS = {
    RepairPhoto.Stage.REPORTED: {
        workflow.MANAGER,
        workflow.ASSIGNEE,
        workflow.TENANT,
        workflow.REPORTER,
    },
    RepairPhoto.Stage.DONE: {workflow.MANAGER, workflow.ASSIGNEE},
}


def _not_allowed():
    return PermissionDenied(
        _("You cannot do this on this repair."), code="repair_action_not_allowed"
    )


def _check_open(repair):
    if repair.status in workflow.FINISHED:
        raise ValidationError(
            {"photo": [_("This repair is finished: its photos can no longer change.")]},
            code="repair_finished",
        )


def add(request, repair, stage, upload, *, actor=None):
    """Adds a photo of `stage` to `repair`. `actor` is the caller's membership when they are
    a member."""
    processed = photos.process(upload)
    with transaction.atomic():
        # Locks the repair, so two uploads at once cannot pass the limit.
        repair = services.locked(repair)
        if not workflow.roles_of(repair, request.user, actor) & TAKERS[stage]:
            raise _not_allowed()
        _check_open(repair)
        count = RepairPhoto.objects.filter(repair=repair, stage=stage).count()
        if count >= MAX_PHOTOS_PER_STAGE:
            raise ValidationError(
                {
                    "photo": [
                        _("Add at most %(count)s photos here.") % {"count": MAX_PHOTOS_PER_STAGE}
                    ]
                },
                code="too_many_photos",
            )
        photo = RepairPhoto(
            organisation_id=repair.organisation_id,
            repair=repair,
            stage=stage,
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
    """Whoever added a photo removes it, as do owners and managers, until the repair is
    confirmed or cancelled."""
    repair = services.locked(photo.repair)
    is_manager = workflow.MANAGER in workflow.roles_of(repair, request.user, actor)
    if not is_manager and photo.uploaded_by_id != request.user.pk:
        raise _not_allowed()
    _check_open(repair)
    files = [photo.image.name, photo.thumbnail.name]
    audit.photo(request, photo, added=False)
    photo.delete()
    transaction.on_commit(lambda: photos.remove_files(files))
