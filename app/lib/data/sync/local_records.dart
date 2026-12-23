import 'package:drift/drift.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/services/sync_api.dart';
import 'package:pms/data/sync/billing_records.dart';
import 'package:pms/data/sync/maintenance_records.dart';
import 'package:pms/data/sync/notification_records.dart';
import 'package:pms/data/sync/property_records.dart';
import 'package:pms/data/sync/staff_records.dart';
import 'package:pms/data/sync/tenancy_records.dart';

/// How synced records of one kind are saved in the phone database. Field
/// names follow the server's JSON.
abstract interface class LocalRecords {
  Future<void> save(Json record);

  Future<void> remove(String id);

  /// The server created this record: swap the phone's temporary ID.
  Future<void> replaceId(String temporaryId, String realId);
}

/// Gives the phone's row [temporaryId] of [table] the server's [realId].
///
/// When the server's answer to the creation was lost, a pull may already have
/// saved the same record under [realId]. That duplicate row of the same
/// record is removed first. This decides no values: the server's current
/// version is saved right after (SyncService), and edits still queued on the
/// phone are decided on the server, newer edit first. Nothing is removed when
/// the phone has no row [temporaryId].
Future<void> giveRealId(
  AppDatabase database,
  TableInfo<Table, dynamic> table,
  String temporaryId,
  String realId,
) async {
  final name = table.actualTableName;
  final ids = [Variable.withString(realId), Variable.withString(temporaryId)];
  await database.customUpdate(
    'DELETE FROM $name WHERE id = ?1 '
    'AND EXISTS (SELECT 1 FROM $name WHERE id = ?2)',
    variables: ids,
    updates: {table},
    updateKind: UpdateKind.delete,
  );
  await database.customUpdate(
    'UPDATE $name SET id = ?1 WHERE id = ?2',
    variables: ids,
    updates: {table},
    updateKind: UpdateKind.update,
  );
}

/// Local records by sync entity name, as the server names them.
Map<String, LocalRecords> localRecords(AppDatabase database) => {
  'countries': _Countries(database),
  'organisations': _Organisations(database),
  'memberships': _Memberships(database),
  ...propertyRecords(database),
  ...tenancyRecords(database),
  ...billingRecords(database),
  ...maintenanceRecords(database),
  ...staffRecords(database),
  ...notificationRecords(database),
};

/// Removes organisations the user no longer belongs to, with their members,
/// properties and tenancies, except ones created on the phone that the server
/// has not seen yet.
Future<void> keepOnlyOrganisations(
  AppDatabase database,
  Set<String> allowed,
  Set<String> unsent,
) async {
  final keep = {...allowed, ...unsent};
  await keepOnlyStaffRecordsOf(database, keep);
  await keepOnlyRepairsOf(database, keep);
  await keepOnlyBillingOf(database, keep);
  await keepOnlyTenanciesOf(database, keep);
  await keepOnlyPropertiesOf(database, keep);
  await (database.delete(
    database.memberships,
  )..where((row) => row.organisationId.isNotIn(keep))).go();
  await (database.delete(
    database.organisations,
  )..where((row) => row.id.isNotIn(keep))).go();
}

class _Countries implements LocalRecords {
  const new(this._database);

  final AppDatabase _database;

  @override
  Future<void> save(Json record) => _database
      .into(_database.countries)
      .insertOnConflictUpdate(
        CountriesCompanion.insert(
          code: record['code'] as String,
          name: record['name'] as String,
          currency: record['currency'] as String,
          callingCode: record['calling_code'] as String,
          trunkPrefix: record['trunk_prefix'] as String,
          nationalNumberLength: record['national_number_length'] as int,
          mobilePrefixes: (record['mobile_prefixes'] as List).cast<String>(),
          languages: (record['languages'] as List).cast<String>(),
          defaultLanguage: record['default_language'] as String,
          timezone: record['timezone'] as String,
          dateFormat: record['date_format'] as String,
        ),
      );

  @override
  Future<void> remove(String id) => (_database.delete(
    _database.countries,
  )..where((row) => row.code.equals(id))).go();

  @override
  Future<void> replaceId(String temporaryId, String realId) async {}
}

class _Organisations implements LocalRecords {
  const new(this._database);

  final AppDatabase _database;

  @override
  Future<void> save(Json record) => _database
      .into(_database.organisations)
      .insertOnConflictUpdate(
        OrganisationsCompanion.insert(
          id: record['id'] as String,
          name: record['name'] as String,
          country: record['country'] as String,
          role: Value(record['role'] as String?),
        ),
      );

  @override
  Future<void> remove(String id) async {
    await (_database.delete(
      _database.memberships,
    )..where((row) => row.organisationId.equals(id))).go();
    await (_database.delete(
      _database.organisations,
    )..where((row) => row.id.equals(id))).go();
  }

  @override
  Future<void> replaceId(String temporaryId, String realId) async {
    await giveRealId(_database, _database.organisations, temporaryId, realId);
    await (_database.update(_database.memberships)
          ..where((row) => row.organisationId.equals(temporaryId)))
        .write(MembershipsCompanion(organisationId: Value(realId)));
  }
}

class _Memberships implements LocalRecords {
  const new(this._database);

  final AppDatabase _database;

  @override
  Future<void> save(Json record) => _database
      .into(_database.memberships)
      .insertOnConflictUpdate(
        MembershipsCompanion.insert(
          id: record['id'] as String,
          organisationId: record['organisation'] as String,
          userId: Value(record['user'] as String?),
          phone: Value(record['phone'] as String?),
          email: Value(record['email'] as String?),
          fullName: Value(record['full_name'] as String? ?? ''),
          role: record['role'] as String,
          jobTitle: Value(record['job_title'] as String? ?? ''),
        ),
      );

  @override
  Future<void> remove(String id) => (_database.delete(
    _database.memberships,
  )..where((row) => row.id.equals(id))).go();

  @override
  Future<void> replaceId(String temporaryId, String realId) =>
      giveRealId(_database, _database.memberships, temporaryId, realId);
}
