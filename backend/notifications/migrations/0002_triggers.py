from django.db import migrations

from sync import triggers

# Personal records: the recipient's ID goes where organisation-owned records put their
# organisation, so a deleted notification is announced to its recipient's phones only
# (sync.pull).
ATTACH = triggers.attach("notifications_notification", "notifications", "id", "recipient_id")
DETACH = triggers.detach("notifications_notification")


class Migration(migrations.Migration):
    dependencies = [
        ("notifications", "0001_initial"),
        ("sync", "0004_refusedchange"),
    ]

    operations = [migrations.RunSQL(ATTACH, reverse_sql=DETACH)]
