"""Photos of an expense's receipt (paper receipts, EBM slips, mobile money messages). They go
through the same checks as property photos (re-encoded, without metadata such as the GPS
position) and are optional; adding or removing one needs a connection. Owners and managers
add and remove them, also long after the expense was recorded; each change is audited."""

from django.db import transaction
from django.utils.translation import gettext_lazy as _
from rest_framework.exceptions import ValidationError

from billing.permissions import require_recorder
from expenses import audit
from expenses.models import Expense, ExpensePhoto
from properties import photos

MAX_PHOTOS = 5


def add(request, expense, upload, *, actor):
    require_recorder(actor)
    if expense.reverses_id is not None:
        raise ValidationError(
            {"expense": [_("Add the receipt to the expense itself, not to its reversal.")]},
            code="photo_of_reversal",
        )
    processed = photos.process(upload)
    with transaction.atomic():
        # Locks the expense, so two uploads at once cannot pass the limit. Expenses are never
        # changed, so this lock is the only thing taken on the row.
        expense = Expense.objects.select_for_update().get(pk=expense.pk)
        count = ExpensePhoto.objects.filter(expense=expense).count()
        if count >= MAX_PHOTOS:
            raise ValidationError(
                {"photo": [_("Add at most %(count)s photos here.") % {"count": MAX_PHOTOS}]},
                code="too_many_photos",
            )
        photo = ExpensePhoto(
            organisation_id=expense.organisation_id,
            expense=expense,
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
        except Exception:
            photos.remove_files(files)
            raise
    return photo


@transaction.atomic
def delete(request, photo, *, actor):
    require_recorder(actor)
    files = [photo.image.name, photo.thumbnail.name]
    audit.photo(request, photo, added=False)
    photo.delete()
    transaction.on_commit(lambda: photos.remove_files(files))
