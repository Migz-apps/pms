import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pms/data/local/app_database.dart';

void main() {
  late Directory folder;

  setUp(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    folder = await Directory.systemTemp.createTemp('pms_migration_');
  });

  tearDown(() => folder.delete(recursive: true));

  test(
    'a phone on version 2 gets the property tables and keeps its data',
    () async {
      final file = File('${folder.path}/pms.sqlite');
      // A version 2 database: today's, without the tables versions 3 and 4
      // added.
      final old = AppDatabase(NativeDatabase(file));
      await old
          .into(old.settings)
          .insert(SettingsCompanion.insert(key: 'language', value: 'rw'));
      for (final table in [
        'replaced_ids',
        'property_photos',
        'units',
        'floors',
        'buildings',
      ]) {
        await old.customStatement('DROP TABLE $table');
      }
      await old.customStatement('PRAGMA user_version = 2');
      await old.close();

      final upgraded = AppDatabase(NativeDatabase(file));
      await upgraded
          .into(upgraded.buildings)
          .insert(
            BuildingsCompanion.insert(
              id: 'b1',
              organisationId: 'o1',
              name: 'Heights',
            ),
          );

      expect(await upgraded.select(upgraded.buildings).get(), hasLength(1));
      expect(
        (await upgraded.select(upgraded.settings).getSingle()).value,
        'rw',
      );
      await upgraded.close();
    },
  );

  test('a phone on version 3 gets the table of replaced IDs', () async {
    final file = File('${folder.path}/pms.sqlite');
    final old = AppDatabase(NativeDatabase(file));
    await old
        .into(old.buildings)
        .insert(
          BuildingsCompanion.insert(id: 'b1', organisationId: 'o1', name: 'A'),
        );
    await old.customStatement('DROP TABLE replaced_ids');
    await old.customStatement('PRAGMA user_version = 3');
    await old.close();

    final upgraded = AppDatabase(NativeDatabase(file));
    await upgraded
        .into(upgraded.replacedIds)
        .insert(ReplacedIdsCompanion.insert(temporaryId: 't1', realId: 'b1'));

    expect(await upgraded.select(upgraded.replacedIds).get(), hasLength(1));
    expect(await upgraded.select(upgraded.buildings).get(), hasLength(1));
    await upgraded.close();
  });
}
