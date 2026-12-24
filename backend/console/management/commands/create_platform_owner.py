from django.core.management.base import BaseCommand, CommandError
from django.db import transaction
from rest_framework.exceptions import ValidationError

from accounts import codes
from accounts.models import User
from audit import actions
from audit.services import record
from console.models import PlatformMember, PlatformRole
from console.signin import find_account
from console.team import check_can_join


class Command(BaseCommand):
    help = (
        "Make the founding owner of the platform team: the one account that adds, changes and "
        "removes the team's owners and support. Run once, with a phone number or email that "
        "is not a landlord, tenant or staff account; running it again for the same account "
        "resets its sign-in (a new password is chosen at the next console sign-in)."
    )

    def add_arguments(self, parser):
        contact = parser.add_mutually_exclusive_group(required=True)
        contact.add_argument("--phone", help="Phone number, for example +250788123456.")
        contact.add_argument("--email", help="Email address.")
        parser.add_argument("--name", default="", help="Full name, for a new account.")

    @transaction.atomic
    def handle(self, *args, **options):
        identifier = options["phone"] or options["email"]
        try:
            field, destination = codes.normalized_destination(identifier)
        except ValidationError as error:
            raise CommandError(_message(error)) from None
        user = find_account(destination)
        others = PlatformMember.objects.filter(user__is_superuser=True)
        if user is not None:
            others = others.exclude(user=user)
        if others.exists():
            msg = "There is already a founding owner. Only one account can be it."
            raise CommandError(msg)
        if user is None:
            if not options["name"]:
                msg = "Give --name: this phone number or email has no account yet."
                raise CommandError(msg)
            user = User.objects.create_user(**{field: destination}, full_name=options["name"])
        elif not PlatformMember.objects.filter(user=user).exists():
            try:
                check_can_join(user)
            except ValidationError as error:
                raise CommandError(_message(error)) from None
        user.is_staff = True
        user.is_superuser = True
        user.set_unusable_password()
        user.save()
        member, _ = PlatformMember.objects.update_or_create(
            user=user, defaults={"role": PlatformRole.OWNER}
        )
        record(actions.PLATFORM_OWNER_SET, target=member)
        self.stdout.write(
            "Founding owner ready. Sign in to the console with this phone number or email; "
            "a password is chosen at the first sign-in."
        )


def _message(error):
    detail = error.detail
    parts = detail.values() if isinstance(detail, dict) else [detail]
    return " ".join(
        " ".join(map(str, part)) if isinstance(part, list) else str(part) for part in parts
    )
