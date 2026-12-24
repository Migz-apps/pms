import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/local/drift_settings_store.dart';
import 'package:pms/data/sync/sync_service.dart';

/// What the signed-in account keeps on the phone, and what happens to it when
/// the account signs in or out. Public data (countries) and the phone's own
/// settings (language, appearance) stay.
class AccountData {
  new(this._database) : _settings = DriftSettingsStore(_database);

  final AppDatabase _database;
  final DriftSettingsStore _settings;

  /// Changes made on the phone and not sent yet.
  Future<int> unsentCount() => _database.outbox.count().getSingle();

  /// Erases the account's records from the phone. Its unsent changes are
  /// parked under its ID, hidden from other accounts, until it signs in here
  /// again.
  Future<void> signOut(String accountId) => _database.transaction(() async {
    final unsent = await (_database.select(
      _database.outbox,
    )..orderBy([(row) => OrderingTerm(expression: row.sequence)])).get();
    for (final change in unsent) {
      await _database
          .into(_database.parkedChanges)
          .insert(
            ParkedChangesCompanion.insert(
              accountId: accountId,
              changeId: change.changeId,
              entity: change.entity,
              operation: change.operation,
              recordId: change.recordId,
              organisationId: Value(change.organisationId),
              fields: change.fields,
              editedAt: change.editedAt,
            ),
          );
    }
    await _database.delete(_database.outbox).go();
    for (final table in <TableInfo<Table, dynamic>>[
      _database.replacedIds,
      _database.notifications,
      _database.expensePhotos,
      _database.expenses,
      _database.repairPhotos,
      _database.repairUpdates,
      _database.repairRequests,
      _database.reversals,
      _database.receipts,
      _database.payments,
      _database.invoices,
      _database.leaseDocuments,
      _database.depositEntries,
      _database.leases,
      _database.tenants,
      _database.propertyPhotos,
      _database.units,
      _database.floors,
      _database.buildings,
      _database.memberships,
      _database.organisations,
    ]) {
      await _database.delete(table).go();
    }
    await _forgetSyncPosition();
  });

  /// The account's parked changes go back in the queue, in their original
  /// order, and the next sync fetches its data in full. Changes made before
  /// anyone signed in stay queued and are sent for this account.
  Future<void> signIn(String accountId) => _database.transaction(() async {
    final parked =
        await (_database.select(_database.parkedChanges)
              ..where((row) => row.accountId.equals(accountId))
              ..orderBy([(row) => OrderingTerm(expression: row.sequence)]))
            .get();
    for (final change in parked) {
      await _database
          .into(_database.outbox)
          .insert(
            OutboxCompanion.insert(
              changeId: change.changeId,
              entity: change.entity,
              operation: change.operation,
              recordId: change.recordId,
              organisationId: Value(change.organisationId),
              fields: change.fields,
              editedAt: change.editedAt,
            ),
          );
    }
    await (_database.delete(
      _database.parkedChanges,
    )..where((row) => row.accountId.equals(accountId))).go();
    await _forgetSyncPosition();
  });

  Future<void> _forgetSyncPosition() async {
    await _settings.delete(cursorKey);
    await _settings.delete(lastSyncedKey);
  }
}

final Provider<AccountData> accountDataProvider = Provider<AccountData>(
  (ref) => AccountData(ref.watch(appDatabaseProvider)),
);
