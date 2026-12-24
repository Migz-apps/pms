import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pms/data/local/billing_tables.dart';
import 'package:pms/data/local/maintenance_tables.dart';
import 'package:pms/data/local/notification_tables.dart';
import 'package:pms/data/local/staff_tables.dart';
import 'package:pms/data/local/tables.dart';
import 'package:pms/data/local/tenancy_tables.dart';
import 'package:pms/data/sync/sync_service.dart' show cursorKey;

part 'app_database.g.dart';

const _databaseName = 'pms';

/// The phone's own copy of the data the app works with, read first by every
/// screen so the app works without a connection.
@DriftDatabase(
  tables: [
    Countries,
    Organisations,
    Memberships,
    Buildings,
    Floors,
    Units,
    PropertyPhotos,
    ReplacedIds,
    Tenants,
    Leases,
    DepositEntries,
    LeaseDocuments,
    Invoices,
    Payments,
    Receipts,
    Reversals,
    Notifications,
    RepairRequests,
    RepairUpdates,
    RepairPhotos,
    Expenses,
    ExpensePhotos,
    Tasks,
    TaskUpdates,
    TaskPhotos,
    BuildingAssignments,
    Outbox,
    ParkedChanges,
    Settings,
  ],
)
class AppDatabase extends _$AppDatabase {
  new(super.e);

  @override
  int get schemaVersion => 11;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      if (from < 2) await migrator.createTable(parkedChanges);
      if (from < 3) {
        for (final table in <TableInfo<Table, dynamic>>[
          buildings,
          floors,
          units,
          propertyPhotos,
        ]) {
          await migrator.createTable(table);
        }
      }
      if (from < 4) await migrator.createTable(replacedIds);
      if (from < 5) {
        for (final table in <TableInfo<Table, dynamic>>[
          tenants,
          leases,
          depositEntries,
          leaseDocuments,
        ]) {
          await migrator.createTable(table);
        }
      }
      // Version 5 phones already have the table; older ones got it whole above.
      if (from == 5) {
        await migrator.addColumn(depositEntries, depositEntries.reverses);
        await migrator.addColumn(depositEntries, depositEntries.madeAt);
        // The next sync receives every record again, with when each deposit
        // entry was made.
        await _forgetSyncPosition();
      }
      if (from < 7) {
        for (final table in <TableInfo<Table, dynamic>>[
          invoices,
          payments,
          receipts,
          reversals,
        ]) {
          await migrator.createTable(table);
        }
      }
      // Phones from version 5 have the leases table; older ones got it whole.
      if (from == 5 || from == 6) {
        for (final column in <GeneratedColumn<Object>>[
          leases.lateFeeKind,
          leases.lateFeeAmount,
          leases.lateFeeCurrency,
          leases.lateFeePercent,
          leases.lateFeeGraceDays,
          leases.billingStartsOn,
        ]) {
          await _addColumnIfMissing(migrator, leases, column);
        }
        // The next sync receives every lease again, with its billing start.
        await _forgetSyncPosition();
      }
      if (from < 8) {
        await migrator.createTable(notifications);
        // Pulls before this version skipped notifications: receive them all.
        await _forgetSyncPosition();
      }
      if (from < 9) {
        for (final table in <TableInfo<Table, dynamic>>[
          repairRequests,
          repairUpdates,
          repairPhotos,
          expenses,
        ]) {
          await migrator.createTable(table);
        }
        // Pulls before this version skipped repairs and costs: receive them.
        await _forgetSyncPosition();
      }
      if (from < 10) {
        for (final table in <TableInfo<Table, dynamic>>[
          tasks,
          taskUpdates,
          taskPhotos,
          buildingAssignments,
        ]) {
          await migrator.createTable(table);
        }
        await _addColumnIfMissing(migrator, memberships, memberships.jobTitle);
        // Pulls before this version skipped tasks and staff's buildings:
        // receive them.
        await _forgetSyncPosition();
      }
      // Receipt photos are new: no earlier pull could have skipped any.
      if (from < 11) await migrator.createTable(expensePhotos);
    },
  );

  Future<void> _addColumnIfMissing(
    Migrator migrator,
    TableInfo<Table, dynamic> table,
    GeneratedColumn<Object> column,
  ) async {
    final existing = await customSelect(
      'SELECT name FROM pragma_table_info(?)',
      variables: [Variable.withString(table.actualTableName)],
    ).map((row) => row.read<String>('name')).get();
    if (!existing.contains(column.name)) {
      await migrator.addColumn(table, column);
    }
  }

  Future<void> _forgetSyncPosition() =>
      (delete(settings)..where((row) => row.key.equals(cursorKey))).go();
}

final Provider<AppDatabase> appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase(driftDatabase(name: _databaseName));
  ref.onDispose(database.close);
  return database;
});
