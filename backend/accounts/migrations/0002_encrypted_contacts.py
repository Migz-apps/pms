import django.core.validators
from django.db import migrations, models

import accounts.encryption
from accounts.encryption import contact_fingerprint, decrypt, encrypt

SELECT_CONTACTS = "SELECT id, phone, email FROM accounts_user"
UPDATE_CONTACTS = (
    "UPDATE accounts_user SET phone = %s, email = %s, phone_fingerprint = %s,"
    " email_fingerprint = %s WHERE id = %s"
)


def _rewrite(schema_editor, transform, with_fingerprints):
    # Raw SQL: the model field would try to decrypt values that are not encrypted yet.
    with schema_editor.connection.cursor() as cursor:
        cursor.execute(SELECT_CONTACTS)
        for user_id, phone, email in cursor.fetchall():
            new_phone = phone and transform(phone)
            new_email = email and transform(email)
            plain_phone, plain_email = (phone, email) if with_fingerprints else (None, None)
            cursor.execute(
                UPDATE_CONTACTS,
                [
                    new_phone,
                    new_email,
                    contact_fingerprint("phone", plain_phone),
                    contact_fingerprint("email", plain_email),
                    user_id,
                ],
            )


def encrypt_contacts(apps, schema_editor):
    _rewrite(schema_editor, encrypt, with_fingerprints=True)


def decrypt_contacts(apps, schema_editor):
    _rewrite(schema_editor, decrypt, with_fingerprints=False)


class Migration(migrations.Migration):
    dependencies = [
        ("accounts", "0001_initial"),
    ]

    operations = [
        migrations.RemoveConstraint(
            model_name='user',
            name='user_has_phone_or_email',
        ),
        migrations.RemoveConstraint(
            model_name='user',
            name='user_email_unique_ignoring_case',
        ),
        migrations.AddField(
            model_name='user',
            name='deleted_at',
            field=models.DateTimeField(blank=True, null=True),
        ),
        migrations.AddField(
            model_name='user',
            name='deletion_requested_at',
            field=models.DateTimeField(blank=True, null=True),
        ),
        migrations.AddField(
            model_name='user',
            name='email_fingerprint',
            field=models.CharField(editable=False, max_length=64, null=True, unique=True),
        ),
        migrations.AddField(
            model_name='user',
            name='phone_fingerprint',
            field=models.CharField(editable=False, max_length=64, null=True, unique=True),
        ),
        migrations.AlterField(
            model_name='user',
            name='email',
            field=accounts.encryption.EncryptedTextField(blank=True, null=True, validators=[django.core.validators.EmailValidator()]),
        ),
        migrations.AlterField(
            model_name='user',
            name='phone',
            field=accounts.encryption.EncryptedTextField(blank=True, null=True, validators=[django.core.validators.RegexValidator('^\\+[1-9]\\d{7,14}$', 'Enter the phone number in international format, e.g. +250788123456.')]),
        ),
        migrations.RunPython(encrypt_contacts, decrypt_contacts),
        migrations.AddConstraint(
            model_name='user',
            constraint=models.CheckConstraint(condition=models.Q(('phone__isnull', False), ('email__isnull', False), ('deleted_at__isnull', False), _connector='OR'), name='user_has_phone_or_email', violation_error_message='Enter a phone number or an email address.'),
        ),
    ]
