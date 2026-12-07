from django.contrib.auth.base_user import BaseUserManager
from django.db.models.functions import Lower


class UserManager(BaseUserManager):
    use_in_migrations = True

    def _create_user(self, phone, email, password, **extra_fields):
        if not phone and not email:
            raise ValueError("A user needs a phone number or an email address.")
        user = self.model(
            phone=phone or None,
            email=self.normalize_email(email) or None,
            **extra_fields,
        )
        # Without a password the account can only sign in with one-time codes.
        user.set_password(password)
        user.full_clean(exclude=["password"])
        user.save(using=self._db)
        return user

    def create_user(self, phone=None, email=None, password=None, **extra_fields):
        extra_fields.setdefault("is_staff", False)
        extra_fields.setdefault("is_superuser", False)
        return self._create_user(phone, email, password, **extra_fields)

    def create_superuser(self, phone=None, email=None, password=None, **extra_fields):
        extra_fields.setdefault("is_staff", True)
        extra_fields.setdefault("is_superuser", True)
        if not password:
            raise ValueError("A superuser needs a password.")
        if extra_fields["is_staff"] is not True or extra_fields["is_superuser"] is not True:
            raise ValueError("A superuser must have is_staff and is_superuser set.")
        return self._create_user(phone, email, password, **extra_fields)

    def get_by_phone_or_email(self, identifier):
        """Find the user an identifier belongs to: an email if it contains "@", else a phone."""
        if "@" in identifier:
            return self.alias(email_lower=Lower("email")).get(email_lower=identifier.lower())
        return self.get(phone=identifier)
