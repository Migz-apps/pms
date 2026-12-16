import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/sync/sync_service.dart';

void main() {
  late Directory folder;

  setUp(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    folder = await Directory.systemTemp.createTemp('pms_migration_');
  });

  tearDown(() => folder.delete(recursive: true));

  test(
    'a phone on version 5 can reverse deposit entries and keeps its data',
    () async {
      final file = File('${folder.path}/pms.sqlite');
      // A version 5 database: today's, without the columns version 6 added.
      final old = AppDatabase(NativeDatabase(file));
      await old.customStatement(
        'ALTER TABLE deposit_entries DROP COLUMN reverses',
      );
      await old.customStatement(
        'ALTER TABLE deposit_entries DROP COLUMN made_at',
      );
      await old.customStatement(
        'INSERT INTO deposit_entries (id, organisation_id, lease_id, kind, '
        'amount, currency, entry_date, reason) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
        ['d1', 'o1', 'l1', 'received', '5.00', 'RWF', '2027-01-01', ''],
      );
      for (final (key, value) in [(cursorKey, '42'), ('language', 'rw')]) {
        await old
            .into(old.settings)
            .insert(SettingsCompanion.insert(key: key, value: value));
      }
      await old.customStatement('PRAGMA user_version = 5');
      await old.close();

      final upgraded = AppDatabase(NativeDatabase(file));
      await upgraded
          .into(upgraded.depositEntries)
          .insert(
            DepositEntriesCompanion.insert(
              id: 'r1',
              organisationId: 'o1',
              leaseId: 'l1',
              kind: 'reversal',
              amount: '5.00',
              currency: 'RWF',
              entryDate: '2027-01-02',
              reverses: const Value('d1'),
              madeAt: const Value(1),
            ),
          );

      final entries = await upgraded.select(upgraded.depositEntries).get();
      expect(entries.map((entry) => entry.id), ['d1', 'r1']);
      expect(entries.first.madeAt, isNull);
      // Every record comes again on the next sync, with when it was made.
      final settings = await upgraded.select(upgraded.settings).get();
      expect(settings.map((setting) => setting.key), ['language']);
      await upgraded.close();
    },
  );
}
