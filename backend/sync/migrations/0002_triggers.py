from django.db import migrations

from sync import triggers

TRACKED = (
    # (table, sync entity, primary key column, organisation column)
    ("countries_country", "countries", "code", ""),
    ("organisations_organisation", "organisations", "id", "id"),
    ("organisations_membership", "memberships", "id", "organisation_id"),
)

ATTACH = triggers.CREATE_FUNCTIONS + "".join(
    triggers.attach(table, entity, pk, organisation) for table, entity, pk, organisation in TRACKED
)
DETACH = "".join(triggers.detach(table) for table, *_ in TRACKED) + triggers.DROP_FUNCTIONS

# Rows that existed before tracking (such as Rwanda) get a sync version, so phones receive them.
STAMP_EXISTING = "".join(
    f"UPDATE {table} SET {pk} = {pk};" for table, _, pk, _ in TRACKED
)


class Migration(migrations.Migration):
    dependencies = [
        ("sync", "0001_initial"),
        ("countries", "0003_sync_fields"),
        ("organisations", "0002_sync_fields"),
    ]

    operations = [
        migrations.RunSQL(ATTACH, reverse_sql=DETACH),
        migrations.RunSQL(STAMP_EXISTING, reverse_sql=migrations.RunSQL.noop),
    ]
