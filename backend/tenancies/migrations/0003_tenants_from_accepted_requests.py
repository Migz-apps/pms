from django.db import migrations

from accounts.encryption import contact_fingerprint

ACCEPTED = "accepted"


def tenants_from_accepted_requests(apps, schema_editor):
    """Before tenant records existed, an accepted request alone made someone a tenant. Each
    becomes a tenant record linked to that account, so nobody loses access."""
    tenant_request = apps.get_model("organisations", "TenantRequest")
    tenant = apps.get_model("tenancies", "Tenant")
    accepted = tenant_request.objects.filter(
        status=ACCEPTED, organisation__closed_at__isnull=True
    ).select_related("user")
    for request in accepted:
        user = request.user
        if tenant.objects.filter(organisation_id=request.organisation_id, user=user).exists():
            continue
        tenant.objects.create(
            organisation_id=request.organisation_id,
            user=user,
            full_name=user.full_name or user.phone or user.email or "",
            phone=user.phone,
            email=user.email,
            phone_fingerprint=contact_fingerprint("phone", user.phone),
            email_fingerprint=contact_fingerprint("email", user.email),
        )


class Migration(migrations.Migration):
    dependencies = [
        ("tenancies", "0002_sync_triggers_and_append_only_deposits"),
        ("organisations", "0003_landlords_and_tenant_requests"),
    ]

    operations = [migrations.RunPython(tenants_from_accepted_requests, migrations.RunPython.noop)]
