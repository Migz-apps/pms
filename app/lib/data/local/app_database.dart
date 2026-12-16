import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
    Outbox,
    ParkedChanges,
    Settings,
  ],
)
class AppDatabase extends _$AppDatabase {
  new(super.e);

  @override
  int get schemaVersion => 6;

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
        await (delete(
          settings,
        )..where((row) => row.key.equals(cursorKey))).go();
      }
    },
  );
}

final Provider<AppDatabase> appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase(driftDatabase(name: _databaseName));
  ref.onDispose(database.close);
  return database;
});
