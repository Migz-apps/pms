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
    'a phone on version 4 gets the tenancy tables and keeps its data',
    () async {
      final file = File('${folder.path}/pms.sqlite');
      // A version 4 database: today's, without the tables version 5 added.
      final old = AppDatabase(NativeDatabase(file));
      await old
          .into(old.buildings)
          .insert(
            BuildingsCompanion.insert(
              id: 'b1',
              organisationId: 'o1',
              name: 'A',
            ),
          );
      for (final table in [
        'lease_documents',
        'deposit_entries',
        'leases',
        'tenants',
      ]) {
        await old.customStatement('DROP TABLE $table');
      }
      await old.customStatement('PRAGMA user_version = 4');
      await old.close();

      final upgraded = AppDatabase(NativeDatabase(file));
      await upgraded
          .into(upgraded.tenants)
          .insert(
            TenantsCompanion.insert(
              id: 't1',
              organisationId: 'o1',
              fullName: 'Aline',
            ),
          );

      expect(await upgraded.select(upgraded.tenants).get(), hasLength(1));
      expect(await upgraded.select(upgraded.buildings).get(), hasLength(1));
      expect(await upgraded.select(upgraded.leases).get(), isEmpty);
      await upgraded.close();
    },
  );
}
