import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/billing.dart';
import 'package:pms/data/models/money.dart';
import 'package:pms/data/models/repair.dart';
import 'package:pms/data/repositories/expense_repository.dart';
import 'package:pms/data/repositories/repair_repository.dart';
import 'package:pms/data/services/maintenance_api.dart';
import 'package:pms/data/services/sync_api.dart';
import 'package:pms/data/sync/outbox_repository.dart';
import 'package:pms/data/sync/sync_service.dart';

import '../account_fakes.dart';
import 'fakes.dart';

final _now = DateTime(2027, 1, 6, 9);
const _cost = Money(2500000, 'RWF');
const RepairDetails _leak = (
  category: RepairCategory.water,
  urgency: RepairUrgency.urgent,
  description: ' The kitchen tap leaks. ',
  mayEnter: true,
  visitTimes: '',
);

Json _repair(String id, {String status = 'reported'}) => {
  'id': id,
  'organisation': 'org-1',
  'building': 'b1',
  'unit': 'u1',
  'lease': 'l1',
  'reported_by': 'tenant-user',
  'reported_by_name': 'Eric',
  'category': 'water',
  'urgency': 'urgent',
  'description': 'The kitchen tap leaks.',
  'may_enter': true,
  'visit_times': '',
  'status': status,
  'assignee': null,
  'assignee_name': 'Claude',
  'worker_name': 'Claude',
  'worker_phone': '+250788000111',
  'rating': null,
  'rating_comment': '',
  'created_at': '2027-01-05T08:00:00Z',
};

Json _expense(String id, {String? reverses}) => {
  'id': id,
  'organisation': 'org-1',
  'building': 'b1',
  'unit': 'u1',
  'repair': 'r1',
  'category': 'repairs',
  'amount': _cost.toApi(),
  'paid_on': '2027-01-06',
  'method': 'cash',
  'paid_to': 'Claude',
  'note': '',
  'reverses': reverses,
  'reason': reverses == null ? '' : 'Twice',
  'made_at': 1798185600000,
  'created_at': '2027-01-06T08:00:00Z',
};

void main() {
  late AppDatabase database;
  late FakeSyncApi api;
  late SyncService sync;
  late RepairRepository repairs;
  late ExpenseRepository expenses;

  setUp(() {
    database = memoryDatabase();
    api = FakeSyncApi();
    sync = SyncService(database, api);
    // Photos are online and tested with the screens: no calls here.
    repairs = RepairRepository(
      database,
      MaintenanceApi(Dio()),
      () {},
      clock: () => _now,
    );
    expenses = ExpenseRepository(database, () {}, clock: () => _now);
  });

  tearDown(() => database.close());

  Future<List<Json>> queued() async => [
    for (final change in await OutboxRepository(database).pending(limit: 10))
      {
        'entity': change.entity,
        'op': change.operation,
        ...(jsonDecode(change.fields) as Map).map(
          (key, value) => MapEntry(key as String, (value as Map)['value']),
        ),
      },
  ];

  test('repairs, their history and costs from the server are kept', () async {
    api.pulls.add({
      ...emptyPull('1', organisations: ['org-1']),
      'changes': {
        'repair_requests': [_repair('r1', status: 'done')],
        'repair_updates': [
          {
            'id': 'h1',
            'organisation': 'org-1',
            'repair': 'r1',
            'kind': 'done',
            'note': 'New washer.',
            'changes': <String, Object?>{},
            'assignee_name': '',
            'rating': null,
            'by_name': 'Claude',
            'created_at': '2027-01-06T08:00:00Z',
          },
        ],
        'expenses': [
          _expense('e1'),
          _expense('e2'),
          _expense('e3', reverses: 'e2'),
        ],
      },
    });

    await sync.syncNow();

    final repair = await database.select(database.repairRequests).getSingle();
    expect((repair.status, repair.assigneeName), ('done', 'Claude'));
    final history = await repairs.watchUpdates('r1').first;
    expect((history.single.kind, history.single.byName), ('done', 'Claude'));
    final costs = await expenses.watchRepairCosts('r1').first;
    // The reversed cost no longer counts.
    expect(repairCost(costs), _cost);
  });

  test('a problem reported offline is queued as the server reads it', () async {
    final id = await repairs.report(
      'org-1',
      buildingId: 'b1',
      unitId: null,
      details: _leak,
      by: testAccount,
    );

    expect(await queued(), [
      {
        'entity': 'repair_requests',
        'op': 'create',
        'building': 'b1',
        'category': 'water',
        'urgency': 'urgent',
        'description': 'The kitchen tap leaks.',
        'may_enter': true,
        'visit_times': '',
      },
    ]);
    final repair = await repairs.watchRepair(id).first;
    expect(
      (repair!.status, repair.reportedByName),
      ('reported', 'Aline Uwase'),
    );
  });

  test(
    'an action changes the repair on the phone until the server answers',
    () async {
      api.pulls.add({
        ...emptyPull('1', organisations: ['org-1']),
        'changes': {
          'repair_requests': [_repair('r1')],
        },
      });
      await sync.syncNow();
      final repair = (await repairs.watchRepair('r1').first)!;

      await repairs.act(
        repair,
        RepairAction.assigned,
        roles: {RepairRole.manager},
        by: testAccount,
        assigneeName: ' Claude the plumber ',
        workerPhone: '0788000111',
      );

      final changed = (await repairs.watchRepair('r1').first)!;
      expect(
        (changed.status, changed.assigneeName),
        ('assigned', 'Claude the plumber'),
      );
      expect((await queued()).single, {
        'entity': 'repair_updates',
        'op': 'create',
        'repair': 'r1',
        'kind': 'assigned',
        'note': '',
        'worker_name': 'Claude the plumber',
        'worker_phone': '0788000111',
      });
      expect(
        () => repairs.act(
          changed,
          RepairAction.confirmed,
          roles: {RepairRole.manager},
          by: testAccount,
        ),
        throwsStateError,
      );
    },
  );

  test('a cost and its reversal recorded offline name the repair', () async {
    api.pulls.add({
      ...emptyPull('1', organisations: ['org-1']),
      'changes': {
        'repair_requests': [_repair('r1', status: 'done')],
      },
    });
    await sync.syncNow();
    final repair = (await repairs.watchRepair('r1').first)!;

    final costId = await expenses.recordRepairCost(
      repair,
      amount: _cost,
      paidOn: DateTime(2027, 1, 6),
      method: PaymentMethod.mobileMoney,
      paidTo: ' Claude ',
    );
    final cost = await (database.select(
      database.expenses,
    )..where((row) => row.id.equals(costId))).getSingle();
    await expenses.reverse(cost, reason: ' Wrong amount ');

    final [record, reversal] = await queued();
    expect(record, {
      'entity': 'expenses',
      'op': 'create',
      'repair': 'r1',
      'category': 'repairs',
      'amount': _cost.toApi(),
      'paid_on': '2027-01-06',
      'method': 'mobile_money',
      'paid_to': 'Claude',
      'note': '',
    });
    expect(reversal, {
      'entity': 'expenses',
      'op': 'create',
      'reverses': costId,
      'reason': 'Wrong amount',
    });
    expect(repairCost(await expenses.watchRepairCosts('r1').first), isNull);
  });
}
