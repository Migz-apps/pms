from django.db import migrations

# MTN numbers start with 78 or 79, Airtel numbers with 72 or 73.
RWANDA = {
    "code": "RW",
    "name": "Rwanda",
    "currency": "RWF",
    "calling_code": "250",
    "trunk_prefix": "0",
    "national_number_length": 9,
    "mobile_prefixes": ["72", "73", "78", "79"],
    "languages": ["rw", "en", "fr"],
    "default_language": "rw",
    "timezone": "Africa/Kigali",
    "date_format": "DD/MM/YYYY",
}


def add_rwanda(apps, schema_editor):
    country = apps.get_model("countries", "Country")
    country.objects.update_or_create(code=RWANDA["code"], defaults=RWANDA)


def remove_rwanda(apps, schema_editor):
    apps.get_model("countries", "Country").objects.filter(code=RWANDA["code"]).delete()


class Migration(migrations.Migration):
    dependencies = [("countries", "0001_initial")]

    operations = [migrations.RunPython(add_rwanda, remove_rwanda)]
