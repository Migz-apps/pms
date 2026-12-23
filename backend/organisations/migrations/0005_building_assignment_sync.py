from django.db import migrations

from sync import triggers

TABLE = "organisations_buildingassignment"


class Migration(migrations.Migration):
    dependencies = [
        ("organisations", "0004_team_invitations_and_buildings"),
        ("sync", "0005_refused_change_server_values"),
    ]

    operations = [
        migrations.RunSQL(
            triggers.attach(TABLE, "building_assignments", "id", "organisation_id"),
            triggers.detach(TABLE),
        ),
    ]
