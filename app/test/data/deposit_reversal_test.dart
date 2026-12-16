import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/lease.dart';
import 'package:pms/data/models/money.dart';
import 'package:pms/data/repositories/lease_repository.dart';
import 'package:pms/data/sync/outbox_repository.dart';
import 'package:pms/data/sync/tenancy_records.dart';

import 'sync/fakes.dart';

final _now = DateTime(2027, 1, 10, 9);

LocalDepositEntry _entry(
  String id,
  DepositKind kind,
  int amount, {
  String? reverses,
  int? madeAt,
}) => LocalDepositEntry(
  id: id,
  organisationId: 'org-1',
  leaseId: 'l1',
  kind: kind.value,
  amount: '$amount.00',
  currency: 'RWF',
  entryDate: '2027-01-01',
  reason: '',
  reverses: reverses,
  madeAt: madeAt,
);

void main() {
  group('deposit held', () {
    test('reversed entries and their reversals count for nothing', () {
      final entries = [
        _entry('d1', DepositKind.received, 300000),
        _entry('d2', DepositKind.refund, 100000),
        _entry('r2', DepositKind.reversal, 100000, reverses: 'd2'),
      ];

      expect(depositHeld('RWF', entries), Money.fromText('300000.00', 'RWF'));
      expect(
        depositHeld('RWF', [
          ...entries,
          _entry('r1', DepositKind.reversal, 300000, reverses: 'd1'),
        ]),
        Money.zero('RWF'),
      );
    });

    test('reversals are found by the entry they undo', () {
      final reversal = _entry('r1', DepositKind.reversal, 5, reverses: 'd1');

      expect(
        reversedEntries([_entry('d1', DepositKind.received, 5), reversal]),
        {'d1': reversal},
      );
    });
  });

  group('the 7 days to reverse', () {
    int daysAgo(int days) =>
        _now.subtract(Duration(days: days)).millisecondsSinceEpoch;

    test('count from when the entry was made', () {
      final recent = _entry('d1', DepositKind.received, 5, madeAt: daysAgo(6));
      final old = _entry('d2', DepositKind.received, 5, madeAt: daysAgo(8));

      expect(withinReversalWindow(recent, _now), isTrue);
      expect(withinReversalWindow(old, _now), isFalse);
    });

    test('an entry whose time is not known yet counts as too old', () {
      expect(
        withinReversalWindow(_entry('d1', DepositKind.received, 5), _now),
        isFalse,
      );
    });
  });

  group('offline', () {
    late AppDatabase database;

    setUp(() => database = memoryDatabase());
    tearDown(() => database.close());

    test('a reversal is saved and queued for the whole amount', () async {
      final leases = LeaseRepository(database, () {}, clock: () => _now);
      final entry = _entry('d1', DepositKind.received, 300000, madeAt: 1);

      final id = await leases.reverseDeposit(entry, reason: ' Typed twice ');

      final saved = await (database.select(
        database.depositEntries,
      )..where((row) => row.id.equals(id))).getSingle();
      expect(
        (saved.kind, saved.reverses, saved.amount, saved.reason),
        ('reversal', 'd1', '300000.00', 'Typed twice'),
      );
      expect(saved.madeAt, _now.millisecondsSinceEpoch);
      final queued = (await OutboxRepository(database).pending(limit: 5))
          .single;
      final fields = jsonDecode(queued.fields) as Map<String, dynamic>;
      expect(queued.operation, 'create');
      expect(fields['reverses'], {'value': 'd1'});
      expect(fields['entry_date'], {'value': '2027-01-10'});
    });

    test('a reversal follows its entry to its real ID', () async {
      final records = tenancyRecords(database)['deposit_entries']!;
      await records.save({
        'id': 'r1',
        'organisation': 'org-1',
        'lease': 'l1',
        'kind': 'reversal',
        'amount': {'amount': '5.00', 'currency': 'RWF'},
        'entry_date': '2027-01-10',
        'reason': 'Typed twice',
        'reverses': 'temporary-d1',
        'made_at': 42,
      });

      await records.replaceId('temporary-d1', 'd1');

      final saved = await database.select(database.depositEntries).getSingle();
      expect((saved.reverses, saved.madeAt), ('d1', 42));
    });
  });
}
