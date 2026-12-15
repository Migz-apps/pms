from django.db import migrations

from sync import triggers


class Migration(migrations.Migration):
    """Records created by sync date their fields from their offline creation, so edits made
    on the same phone before it synced are no longer refused as older. Rows already stored
    keep their change times."""

    dependencies = [
        ("sync", "0002_triggers"),
    ]

    operations = [
        migrations.RunSQL(
            triggers.TRACK_CHANGE_WITH_OFFLINE_CREATIONS,
            reverse_sql=triggers.CREATE_FUNCTIONS,
        ),
    ]
