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

  test('a phone on version 10 gets receipt photos and keeps its expenses and '
      'sync position', () async {
    final file = File('${folder.path}/pms.sqlite');
    // A version 10 database: today's, without receipt photos.
    final old = AppDatabase(NativeDatabase(file));
    await old.customStatement('DROP TABLE expense_photos');
    await old.customStatement(
      'INSERT INTO expenses (id, organisation_id, building_id, category, '
      'amount, currency, paid_on, method, created_at) '
      "VALUES ('e1', 'org-1', 'b1', 'repairs', '15000.00', 'RWF', "
      "'2026-12-20', 'cash', 1)",
    );
    await old
        .into(old.settings)
        .insert(SettingsCompanion.insert(key: cursorKey, value: '42'));
    await old.customStatement('PRAGMA user_version = 10');
    await old.close();

    final upgraded = AppDatabase(NativeDatabase(file));

    expect(await upgraded.select(upgraded.expensePhotos).get(), isEmpty);
    final expense = await upgraded.select(upgraded.expenses).getSingle();
    expect((expense.id, expense.amount), ('e1', '15000.00'));
    final settings = await upgraded.select(upgraded.settings).get();
    expect(settings.map((setting) => setting.value), ['42']);
    await upgraded.close();
  });
}
