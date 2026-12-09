import uuid

import django.db.models.deletion
from django.conf import settings
from django.db import migrations, models

import accounts.encryption
import core.db


class Migration(migrations.Migration):
    dependencies = [
        ("accounts", "0002_encrypted_contacts"),
    ]

    operations = [
        migrations.CreateModel(
            name='DeviceToken',
            fields=[
                ('digest', models.CharField(max_length=128, primary_key=True, serialize=False)),
                ('token_key', models.CharField(db_index=True, max_length=25)),
                ('created', models.DateTimeField(auto_now_add=True)),
                ('expiry', models.DateTimeField(blank=True, null=True)),
                ('device_id', models.UUIDField(default=uuid.uuid4, editable=False, unique=True)),
                ('device_name', models.CharField(blank=True, max_length=100)),
            ],
            options={
                'abstract': False,
            },
        ),
        migrations.CreateModel(
            name='SignInCode',
            fields=[
                ('id', models.UUIDField(db_default=core.db.UUIDv7(), editable=False, primary_key=True, serialize=False)),
                ('created_at', models.DateTimeField(auto_now_add=True)),
                ('updated_at', models.DateTimeField(auto_now=True)),
                ('purpose', models.CharField(choices=[('sign_in', 'Sign in'), ('change_contact', 'Change phone or email')], max_length=16)),
                ('destination', accounts.encryption.EncryptedTextField()),
                ('destination_fingerprint', models.CharField(max_length=64)),
                ('code_hash', models.CharField(max_length=64)),
                ('expires_at', models.DateTimeField()),
                ('failed_attempts', models.PositiveSmallIntegerField(default=0)),
                ('used_at', models.DateTimeField(blank=True, null=True)),
                ('ip_address', models.GenericIPAddressField(blank=True, null=True)),
            ],
        ),
        migrations.AddField(
            model_name='devicetoken',
            name='user',
            field=models.ForeignKey(on_delete=django.db.models.deletion.CASCADE, related_name='auth_token_set', to=settings.AUTH_USER_MODEL),
        ),
        migrations.AddField(
            model_name='signincode',
            name='user',
            field=models.ForeignKey(blank=True, null=True, on_delete=django.db.models.deletion.CASCADE, related_name='+', to=settings.AUTH_USER_MODEL),
        ),
        migrations.AddIndex(
            model_name='signincode',
            index=models.Index(fields=['destination_fingerprint', '-created_at'], name='code_by_destination'),
        ),
        migrations.AddIndex(
            model_name='signincode',
            index=models.Index(fields=['ip_address', '-created_at'], name='code_by_ip'),
        ),
        migrations.AddIndex(
            model_name='signincode',
            index=models.Index(fields=['-created_at'], name='code_by_age'),
        ),
    ]
