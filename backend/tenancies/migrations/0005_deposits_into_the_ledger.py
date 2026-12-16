from django.db import migrations

from ledger.chart import ACCOUNT_TYPES, DEPOSIT_POSTINGS

SOURCE_TYPE = "tenancies.depositentry"


def deposits_into_the_ledger(apps, schema_editor):
    """Posts every deposit entry recorded before the ledger existed, dated with its own
    entry date. Entries already posted are left alone, so running it twice is safe."""
    deposit_entry = apps.get_model("tenancies", "DepositEntry")
    account_model = apps.get_model("ledger", "Account")
    transaction_model = apps.get_model("ledger", "LedgerTransaction")
    line_model = apps.get_model("ledger", "LedgerLine")

    accounts = {}

    def account(organisation_id, code):
        if (organisation_id, code) not in accounts:
            accounts[organisation_id, code], _ = account_model.objects.get_or_create(
                organisation_id=organisation_id, code=code, defaults={"type": ACCOUNT_TYPES[code]}
            )
        return accounts[organisation_id, code]

    posted = set(
        transaction_model.objects.filter(source_type=SOURCE_TYPE).values_list(
            "source_id", flat=True
        )
    )
    entries = deposit_entry.objects.select_related("lease__unit").order_by(
        "entry_date", "created_at"
    )
    for entry in entries:
        if str(entry.pk) in posted:
            continue
        kind, debit, credit = DEPOSIT_POSTINGS[entry.kind]
        posting = transaction_model.objects.create(
            organisation_id=entry.organisation_id,
            occurred_on=entry.entry_date,
            kind=kind,
            currency=entry.amount_currency,
            source_type=SOURCE_TYPE,
            source_id=str(entry.pk),
            created_by_id=entry.recorded_by_id,
        )
        lease = entry.lease
        links = {
            "lease_id": lease.pk,
            "tenant_id": lease.tenant_id,
            "unit_id": lease.unit_id,
            "building_id": lease.unit.building_id,
        }
        line_model.objects.bulk_create(
            line_model(
                transaction=posting,
                account=account(entry.organisation_id, code),
                amount_hundredths=hundredths,
                amount_currency=entry.amount_currency,
                **links,
            )
            for code, hundredths in (
                (debit, entry.amount_hundredths),
                (credit, -entry.amount_hundredths),
            )
        )


class Migration(migrations.Migration):
    dependencies = [
        ("tenancies", "0004_deposit_reversals_and_client_ids"),
        ("ledger", "0002_database_rules"),
    ]

    # Undoing leaves the ledger as it is: it is append-only, and running this again
    # skips what is already posted.
    operations = [migrations.RunPython(deposits_into_the_ledger, migrations.RunPython.noop)]
