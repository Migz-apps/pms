from django.db import migrations

from sync import triggers

ATTACH = triggers.attach("expenses_expensephoto", "expense_photos", "id", "organisation_id")
DETACH = triggers.detach("expenses_expensephoto")


class Migration(migrations.Migration):
    dependencies = [
        ("expenses", "0003_categories_places_and_receipt_photos"),
    ]

    operations = [
        migrations.RunSQL(ATTACH, reverse_sql=DETACH),
    ]
