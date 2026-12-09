import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pms/data/local/tables.dart';

part 'app_database.g.dart';

const _databaseName = 'pms';

/// The phone's own copy of the data the app works with, read first by every
/// screen so the app works without a connection.
@DriftDatabase(
  tables: [
    Countries,
    Organisations,
    Memberships,
    Outbox,
    ParkedChanges,
    Settings,
  ],
)
class AppDatabase extends _$AppDatabase {
  new(super.e);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      if (from < 2) await migrator.createTable(parkedChanges);
    },
  );
}

final Provider<AppDatabase> appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase(driftDatabase(name: _databaseName));
  ref.onDispose(database.close);
  return database;
});
