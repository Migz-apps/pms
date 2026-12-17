import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/sync/sync_service.dart';

const _billingTables = ['invoices', 'payments', 'receipts', 'reversals'];
const _leaseColumns = [
  'late_fee_kind',
  'late_fee_amount',
  'late_fee_currency',
  'late_fee_percent',
  'late_fee_grace_days',
  'billing_starts_on',
];

void main() {
  late Directory folder;

  setUp(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    folder = await Directory.systemTemp.createTemp('pms_migration_');
  });

  tearDown(() => folder.delete(recursive: true));

  test('a phone on version 6 gets billing and keeps its leases', () async {
    final file = File('${folder.path}/pms.sqlite');
    // A version 6 database: today's, without what version 7 added.
    final old = AppDatabase(NativeDatabase(file));
    for (final table in _billingTables) {
      await old.customStatement('DROP TABLE $table');
    }
    for (final column in _leaseColumns) {
      await old.customStatement('ALTER TABLE leases DROP COLUMN $column');
    }
    await old.customStatement(
      'INSERT INTO leases (id, organisation_id, unit_id, tenant_id, '
      'start_date, rent_amount, rent_currency, rent_period_months, due_day, '
      'acknowledged) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
      ['l1', 'o1', 'u1', 't1', '2027-01-01', '150000.00', 'RWF', 1, 5, 1],
    );
    for (final (key, value) in [(cursorKey, '42'), ('language', 'rw')]) {
      await old
          .into(old.settings)
          .insert(SettingsCompanion.insert(key: key, value: value));
    }
    await old.customStatement('PRAGMA user_version = 6');
    await old.close();

    final upgraded = AppDatabase(NativeDatabase(file));
    final lease = await upgraded.select(upgraded.leases).getSingle();

    expect(
      (lease.id, lease.lateFeeKind, lease.billingStartsOn),
      ('l1', null, null),
    );
    for (final table in _billingTables) {
      final rows = await upgraded.customSelect('SELECT * FROM $table').get();
      expect(rows, isEmpty);
    }
    // Every lease comes again on the next sync, with its billing start.
    final settings = await upgraded.select(upgraded.settings).get();
    expect(settings.map((setting) => setting.key), ['language']);
    await upgraded.close();
  });
}
