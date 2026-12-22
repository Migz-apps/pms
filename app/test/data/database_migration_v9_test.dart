import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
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

  test('a phone on version 8 gets repairs and receives them all', () async {
    final file = File('${folder.path}/pms.sqlite');
    // A version 8 database: today's, without repairs and their costs.
    final old = AppDatabase(NativeDatabase(file));
    for (final table in [
      'expenses',
      'repair_photos',
      'repair_updates',
      'repair_requests',
    ]) {
      await old.customStatement('DROP TABLE $table');
    }
    for (final (key, value) in [(cursorKey, '42'), ('language', 'rw')]) {
      await old
          .into(old.settings)
          .insert(SettingsCompanion.insert(key: key, value: value));
    }
    await old.customStatement('PRAGMA user_version = 8');
    await old.close();

    final upgraded = AppDatabase(NativeDatabase(file));

    expect(await upgraded.select(upgraded.repairRequests).get(), isEmpty);
    expect(await upgraded.select(upgraded.expenses).get(), isEmpty);
    // Earlier pulls skipped repairs: the next sync sends them all.
    final settings = await upgraded.select(upgraded.settings).get();
    expect(settings.map((setting) => setting.key), ['language']);
    await upgraded.close();
  });
}
