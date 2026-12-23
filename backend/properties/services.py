"""Building, floor, unit and photo changes, shared by the API views and offline sync so both
apply the same rules, audit log and change events. Each runs in one transaction."""

from django.db import transaction
from django.utils.translation import gettext_lazy as _
from rest_framework.exceptions import PermissionDenied, ValidationError

from maintenance.models import RepairRequest
from organisations.permissions import MANAGERS_ONLY
from organisations.roles import Permission
from organisations.services import managers_of
from properties import audit, photos
from properties.models import Building, Floor, PropertyPhoto, Unit
from sync.events import record_change
from sync.models import ChangeEvent
from tasks.models import Task
from tenancies.models import Lease

# Sync entity names, as phones know them.
ENTITIES = {
    Building: "buildings",
    Floor: "floors",
    Unit: "units",
    PropertyPhoto: "property_photos",
}


def require_property_manager(actor):
    if not actor.can(Permission.MANAGE_PROPERTIES):
        raise PermissionDenied(MANAGERS_ONLY, code="role_not_allowed")


@transaction.atomic
def create(request, actor, serializer):
    require_property_manager(actor)
    instance = serializer.save(organisation=actor.organisation)
    audit.created(request, instance)
    _event(request, instance, ChangeEvent.Kind.CREATED, audit.snapshot(instance))
    return instance


@transaction.atomic
def update(request, actor, serializer):
    require_property_manager(actor)
    before = audit.snapshot(serializer.instance)
    instance = serializer.save()
    changes = audit.updated(request, instance, before)
    if changes:
        _event(request, instance, ChangeEvent.Kind.UPDATED, changes)
    return instance


@transaction.atomic
def delete(request, actor, instance):
    """Deleting a building also deletes its floors, units and photos.

    Allowed while nothing depends on the record. Later steps (payments) add their checks
    here; from then on, records with history can only be archived.
    """
    require_property_manager(actor)
    _check_no_leases(instance)
    _check_no_repairs(instance)
    _check_no_tasks(instance)
    files = photos.files_of(instance)
    audit.deleted(request, instance)
    _event(request, instance, ChangeEvent.Kind.DELETED, audit.snapshot(instance))
    instance.delete()
    transaction.on_commit(lambda: photos.remove_files(files))


def _check_no_leases(instance):
    """A building or unit that has been let keeps its history: archive it instead."""
    leases = (
        Lease.objects.filter(unit=instance)
        if isinstance(instance, Unit)
        else Lease.objects.filter(unit__building=instance)
        if isinstance(instance, Building)
        else Lease.objects.none()
    )
    if leases.exists():
        field = "unit" if isinstance(instance, Unit) else "building"
        raise ValidationError(
            {field: _("This place has a lease. Archive it instead.")}, code="has_leases"
        )


def _check_no_repairs(instance):
    """Repairs keep their place, and their costs stay in its accounts: archive it instead."""
    if isinstance(instance, Unit):
        field, repairs = "unit", RepairRequest.objects.filter(unit=instance)
    elif isinstance(instance, Building):
        field, repairs = "building", RepairRequest.objects.filter(building=instance)
    else:
        return
    if repairs.exists():
        raise ValidationError(
            {field: _("This place has repairs. Archive it instead.")}, code="has_repairs"
        )


def _check_no_tasks(instance):
    """Tasks keep their place and its history: archive it instead."""
    if isinstance(instance, Unit):
        field, tasks = "unit", Task.objects.filter(unit=instance)
    elif isinstance(instance, Building):
        field, tasks = "building", Task.objects.filter(building=instance)
    else:
        return
    if tasks.exists():
        raise ValidationError(
            {field: _("This place has tasks. Archive it instead.")}, code="has_tasks"
        )


def add_photo(request, actor, target, upload):
    """Adds a photo to a building or a unit (`target`). Photos are always optional."""
    require_property_manager(actor)
    processed = photos.process(upload)
    with transaction.atomic():
        # Locks the building or unit, so two uploads at once cannot pass the limit.
        type(target).objects.select_for_update().get(pk=target.pk)
        owner = {"unit": target} if isinstance(target, Unit) else {"building": target}
        count = PropertyPhoto.objects.filter(**owner).count()
        if count >= photos.MAX_PHOTOS_PER_PLACE:
            raise ValidationError(
                {
                    "photo": [
                        _("A place can have at most %(count)s photos.")
                        % {"count": photos.MAX_PHOTOS_PER_PLACE}
                    ]
                },
                code="too_many_photos",
            )
        photo = PropertyPhoto(
            organisation=actor.organisation,
            uploaded_by=request.user,
            width=processed.width,
            height=processed.height,
            position=count,
            **owner,
        )
        photo.image.save("photo.jpg", processed.image, save=False)
        photo.thumbnail.save("photo.jpg", processed.thumbnail, save=False)
        files = [photo.image.name, photo.thumbnail.name]
        try:
            photo.save()
            audit.created(request, photo)
            _event(request, photo, ChangeEvent.Kind.CREATED, audit.snapshot(photo))
        except Exception:
            photos.remove_files(files)
            raise
    return photo


def _event(request, instance, kind, fields):
    record_change(
        request,
        ENTITIES[type(instance)],
        instance.pk,
        kind,
        organisation_id=instance.organisation_id,
        fields=fields,
        recipient_ids=managers_of(instance.organisation_id),
    )
