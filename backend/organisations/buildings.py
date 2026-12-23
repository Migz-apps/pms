"""Which buildings a member works with: owners and managers every building of their
organisation, staff only the buildings assigned to them. Records are reached through their
building, so each check names the path from the queried records to it, such as "pk" for
buildings or "unit__building" for units' records."""

from django.db.models import Q

from organisations.models import BuildingAssignment, Membership, Role


def every_building_of(user, organisation_ids):
    """The organisations among `organisation_ids` where `user` sees every building."""
    return (
        Membership.objects.filter(user=user, organisation_id__in=organisation_ids)
        .exclude(role=Role.STAFF)
        .values("organisation_id")
    )


def assigned_to(user):
    """The buildings `user` works in as staff."""
    return BuildingAssignment.objects.filter(
        membership__user=user, membership__role=Role.STAFF
    ).values("building_id")


def in_my_buildings(user, organisation_ids, *building_paths):
    """A filter for sync: records of `organisation_ids` that `user` may see, reached through
    any of `building_paths`."""
    mine = assigned_to(user)
    reached = Q()
    for path in building_paths:
        reached |= Q(**{f"{path}__in": mine})
    return Q(organisation_id__in=every_building_of(user, organisation_ids)) | reached


def for_member(queryset, membership, *building_paths):
    """For API views: `queryset` narrowed to the buildings of the active `membership`."""
    if membership.role != Role.STAFF:
        return queryset
    mine = BuildingAssignment.objects.filter(membership=membership).values("building_id")
    reached = Q()
    for path in building_paths:
        reached |= Q(**{f"{path}__in": mine})
    return queryset.filter(reached)


def works_in(membership, building_id):
    """Whether `membership` may act on records of the building `building_id`."""
    if membership.role != Role.STAFF:
        return True
    return BuildingAssignment.objects.filter(
        membership=membership, building_id=building_id
    ).exists()
