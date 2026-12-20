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

  test('a phone on version 7 gets the inbox and receives it all', () async {
    final file = File('${folder.path}/pms.sqlite');
    // A version 7 database: today's, without the inbox.
    final old = AppDatabase(NativeDatabase(file));
    await old.customStatement('DROP TABLE notifications');
    for (final (key, value) in [(cursorKey, '42'), ('language', 'fr')]) {
      await old
          .into(old.settings)
          .insert(SettingsCompanion.insert(key: key, value: value));
    }
    await old.customStatement('PRAGMA user_version = 7');
    await old.close();

    final upgraded = AppDatabase(NativeDatabase(file));

    expect(await upgraded.select(upgraded.notifications).get(), isEmpty);
    // Earlier pulls skipped notifications: the next sync sends them all.
    final settings = await upgraded.select(upgraded.settings).get();
    expect(settings.map((setting) => setting.key), ['language']);
    await upgraded.close();
  });
}
