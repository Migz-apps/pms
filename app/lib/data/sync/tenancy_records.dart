import 'package:drift/drift.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/services/sync_api.dart';
import 'package:pms/data/sync/billing_records.dart';
import 'package:pms/data/sync/local_records.dart';

/// How synced tenants, leases, deposit entries and lease documents are saved
/// on the phone.
Map<String, LocalRecords> tenancyRecords(AppDatabase database) => {
  'tenants': _Tenants(database),
  'leases': _Leases(database),
  'deposit_entries': _DepositEntries(database),
  'lease_documents': _LeaseDocuments(database),
};

/// Removes the tenancies of organisations not in [keep].
Future<void> keepOnlyTenanciesOf(AppDatabase database, Set<String> keep) async {
  await (database.delete(
    database.leaseDocuments,
  )..where((row) => row.organisationId.isNotIn(keep))).go();
  await (database.delete(
    database.depositEntries,
  )..where((row) => row.organisationId.isNotIn(keep))).go();
  await (database.delete(
    database.leases,
  )..where((row) => row.organisationId.isNotIn(keep))).go();
  await (database.delete(
    database.tenants,
  )..where((row) => row.organisationId.isNotIn(keep))).go();
}

/// An amount as the server sends it: {"amount": "150000.00", "currency": ...}.
(String?, String?) _money(Object? json) => json is Map
    ? (json['amount'] as String, json['currency'] as String)
    : (null, null);

class _Tenants implements LocalRecords {
  const new(this._database);

  final AppDatabase _database;

  @override
  Future<void> save(Json record) => _database
      .into(_database.tenants)
      .insertOnConflictUpdate(
        TenantsCompanion.insert(
          id: record['id'] as String,
          organisationId: record['organisation'] as String,
          fullName: record['full_name'] as String,
          phone: Value(record['phone'] as String?),
          // Staff receive less: what is not sent stays empty.
          email: Value(record['email'] as String?),
          notes: Value(record['notes'] as String? ?? ''),
          linked: Value(record['linked'] as bool? ?? false),
          currentUnitId: Value(record['current_unit'] as String?),
          archived: Value(record['archived'] as bool? ?? false),
        ),
      );

  @override
  Future<void> remove(String id) => (_database.delete(
    _database.tenants,
  )..where((row) => row.id.equals(id))).go();

  @override
  Future<void> replaceId(String temporaryId, String realId) async {
    await giveRealId(_database, _database.tenants, temporaryId, realId);
    await (_database.update(_database.leases)
          ..where((row) => row.tenantId.equals(temporaryId)))
        .write(LeasesCompanion(tenantId: Value(realId)));
  }
}

class _Leases implements LocalRecords {
  const new(this._database);

  final AppDatabase _database;

  @override
  Future<void> save(Json record) {
    final (rent, rentCurrency) = _money(record['rent']);
    final (deposit, depositCurrency) = _money(record['deposit']);
    final (lateFee, lateFeeCurrency) = _money(record['late_fee_amount']);
    return _database
        .into(_database.leases)
        .insertOnConflictUpdate(
          LeasesCompanion.insert(
            id: record['id'] as String,
            organisationId: record['organisation'] as String,
            unitId: record['unit'] as String,
            tenantId: record['tenant'] as String,
            startDate: record['start_date'] as String,
            endDate: Value(record['end_date'] as String?),
            rentAmount: rent!,
            rentCurrency: rentCurrency!,
            rentPeriodMonths: record['rent_period_months'] as int,
            dueDay: record['due_day'] as int,
            depositAmount: Value(deposit),
            depositCurrency: Value(depositCurrency),
            noticeDays: Value(record['notice_days'] as int?),
            lateFeeKind: Value(record['late_fee_kind'] as String?),
            lateFeeAmount: Value(lateFee),
            lateFeeCurrency: Value(lateFeeCurrency),
            lateFeePercent: Value(record['late_fee_percent'] as String?),
            lateFeeGraceDays: Value(record['late_fee_grace_days'] as int?),
            billingStartsOn: Value(record['billing_starts_on'] as String?),
            endedOn: Value(record['ended_on'] as String?),
            acknowledged: Value(record['acknowledged'] as bool? ?? false),
          ),
        );
  }

  /// Its deposit entries, documents and billing go with it, as on the server.
  @override
  Future<void> remove(String id) async {
    await removeBillingOfLease(_database, id);
    await (_database.delete(
      _database.leaseDocuments,
    )..where((row) => row.leaseId.equals(id))).go();
    await (_database.delete(
      _database.depositEntries,
    )..where((row) => row.leaseId.equals(id))).go();
    await (_database.delete(
      _database.leases,
    )..where((row) => row.id.equals(id))).go();
  }

  @override
  Future<void> replaceId(String temporaryId, String realId) async {
    await giveRealId(_database, _database.leases, temporaryId, realId);
    await (_database.update(_database.depositEntries)
          ..where((row) => row.leaseId.equals(temporaryId)))
        .write(DepositEntriesCompanion(leaseId: Value(realId)));
    await giveBillingTheRealLease(_database, temporaryId, realId);
  }
}

class _DepositEntries implements LocalRecords {
  const new(this._database);

  final AppDatabase _database;

  @override
  Future<void> save(Json record) {
    final (amount, currency) = _money(record['amount']);
    return _database
        .into(_database.depositEntries)
        .insertOnConflictUpdate(
          DepositEntriesCompanion.insert(
            id: record['id'] as String,
            organisationId: record['organisation'] as String,
            leaseId: record['lease'] as String,
            kind: record['kind'] as String,
            amount: amount!,
            currency: currency!,
            entryDate: record['entry_date'] as String,
            reason: Value(record['reason'] as String? ?? ''),
            reverses: Value(record['reverses'] as String?),
            madeAt: Value(record['made_at'] as int?),
          ),
        );
  }

  @override
  Future<void> remove(String id) => (_database.delete(
    _database.depositEntries,
  )..where((row) => row.id.equals(id))).go();

  /// A reversal made before its entry was sent names the temporary ID too.
  @override
  Future<void> replaceId(String temporaryId, String realId) async {
    await giveRealId(_database, _database.depositEntries, temporaryId, realId);
    await (_database.update(_database.depositEntries)
          ..where((row) => row.reverses.equals(temporaryId)))
        .write(DepositEntriesCompanion(reverses: Value(realId)));
  }
}

/// Read only: documents are added and removed online.
class _LeaseDocuments implements LocalRecords {
  const new(this._database);

  final AppDatabase _database;

  @override
  Future<void> save(Json record) => _database
      .into(_database.leaseDocuments)
      .insertOnConflictUpdate(
        LeaseDocumentsCompanion.insert(
          id: record['id'] as String,
          organisationId: record['organisation'] as String,
          leaseId: record['lease'] as String,
          kind: record['kind'] as String,
          pages: record['pages'] as int,
          sizeBytes: record['size_bytes'] as int,
          position: record['position'] as int,
        ),
      );

  @override
  Future<void> remove(String id) => (_database.delete(
    _database.leaseDocuments,
  )..where((row) => row.id.equals(id))).go();

  @override
  Future<void> replaceId(String temporaryId, String realId) async {}
}
