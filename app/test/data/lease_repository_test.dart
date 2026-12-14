import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/lease.dart';
import 'package:pms/data/models/money.dart';
import 'package:pms/data/repositories/lease_repository.dart';

import 'sync/fakes.dart';

void main() {
  late AppDatabase database;
  late LeaseRepository leases;

  setUp(() {
    database = memoryDatabase();
    leases = LeaseRepository(database, () {});
  });

  tearDown(() => database.close());

  LeaseTerms terms({
    Money rent = const Money(15000000, 'RWF'),
    int dueDay = 5,
  }) => LeaseTerms(
    startDate: DateTime(2027),
    rent: rent,
    period: RentPeriod.monthly,
    dueDay: dueDay,
  );

  Future<LocalLease> created() async {
    await leases.createLease(
      organisationId: 'org-1',
      unitId: 'u1',
      tenantId: 't1',
      terms: terms(),
    );
    await database.delete(database.outbox).go();
    return await database.select(database.leases).getSingle();
  }

  Future<List<Map<String, dynamic>>> queuedFields() async => [
    for (final change in await database.select(database.outbox).get())
      jsonDecode(change.fields) as Map<String, dynamic>,
  ];

  test('an unchanged amount is not sent again', () async {
    final lease = await created();

    await leases.updateLease(lease, terms(dueDay: 10));

    expect((await queuedFields()).single.keys, ['due_day']);
  });

  test(
    'a changed rent is sent with the amount the phone started from',
    () async {
      final lease = await created();

      await leases.updateLease(
        lease,
        terms(rent: const Money(16000000, 'RWF')),
      );

      expect((await queuedFields()).single['rent'], {
        'value': {'amount': '160000.00', 'currency': 'RWF'},
        'base': {'amount': '150000.00', 'currency': 'RWF'},
      });
    },
  );

  test('changing a confirmed term shows it as unconfirmed at once', () async {
    await created();
    await database
        .update(database.leases)
        .write(const LeasesCompanion(acknowledged: Value(true)));

    await leases.updateLease(
      await database.select(database.leases).getSingle(),
      terms(dueDay: 10),
    );

    expect(
      (await database.select(database.leases).getSingle()).acknowledged,
      isFalse,
    );
  });

  test('ending keeps the lease with its date', () async {
    final lease = await created();

    await leases.endLease(lease, DateTime(2027, 6, 30));

    expect(
      (await database.select(database.leases).getSingle()).endedOn,
      '2027-06-30',
    );
  });

  test('deposit entries are recorded and only ever added', () async {
    final lease = await created();

    await leases.recordDeposit(
      lease,
      kind: DepositKind.received,
      amount: const Money(30000000, 'RWF'),
      day: DateTime(2027),
    );
    await leases.recordDeposit(
      lease,
      kind: DepositKind.deduction,
      amount: const Money(5000000, 'RWF'),
      day: DateTime(2027, 12, 31),
      reason: 'Broken window',
    );

    final entries = await database.select(database.depositEntries).get();
    expect(depositHeld('RWF', entries), const Money(25000000, 'RWF'));
    final operations = [
      for (final change in await database.select(database.outbox).get())
        change.operation,
    ];
    expect(operations, ['create', 'create']);
  });
}
