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

  test(
    'a phone on version 9 gets tasks, job titles and keeps its members',
    () async {
      final file = File('${folder.path}/pms.sqlite');
      // A version 9 database: today's, without tasks, assignments and titles.
      final old = AppDatabase(NativeDatabase(file));
      for (final table in [
        'task_photos',
        'task_updates',
        'tasks',
        'building_assignments',
      ]) {
        await old.customStatement('DROP TABLE $table');
      }
      await old.customStatement(
        'ALTER TABLE memberships DROP COLUMN job_title',
      );
      await old.customStatement(
        'INSERT INTO memberships (id, organisation_id, full_name, role) '
        "VALUES ('m1', 'org-1', 'Eric', 'staff')",
      );
      for (final (key, value) in [(cursorKey, '42'), ('language', 'rw')]) {
        await old
            .into(old.settings)
            .insert(SettingsCompanion.insert(key: key, value: value));
      }
      await old.customStatement('PRAGMA user_version = 9');
      await old.close();

      final upgraded = AppDatabase(NativeDatabase(file));

      expect(await upgraded.select(upgraded.tasks).get(), isEmpty);
      expect(
        await upgraded.select(upgraded.buildingAssignments).get(),
        isEmpty,
      );
      final member = await upgraded.select(upgraded.memberships).getSingle();
      expect((member.fullName, member.jobTitle), ('Eric', ''));
      // Earlier pulls skipped tasks: the next sync sends them all.
      final settings = await upgraded.select(upgraded.settings).get();
      expect(settings.map((setting) => setting.key), ['language']);
      await upgraded.close();
    },
  );
}
