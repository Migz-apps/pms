import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/sync/outbox_repository.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/core/ui/money_record_tile.dart';
import 'package:pms/ui/core/ui/repair_tile.dart';

import '../core/test_app.dart';
import '../properties/property_harness.dart';
import 'repair_harness.dart';

Finder _pageScroll() => find
    .byWidgetPredicate(
      (widget) =>
          widget is Scrollable && widget.axisDirection == AxisDirection.down,
    )
    .first;

Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.scrollUntilVisible(target, 200, scrollable: _pageScroll());
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> _choose(WidgetTester tester, String field, String item) async {
  await _tap(tester, find.text(field).last);
  await tester.tap(find.text(item).last);
  await tester.pumpAndSettle();
}

/// What is waiting to be sent, each change with its values.
Future<List<Map<String, Object?>>> _queued(
  WidgetTester tester,
  AppDatabase database,
) async {
  final changes = await tester.runAsync(
    () => OutboxRepository(database).pending(limit: 20),
  );
  return [
    for (final change in changes!)
      {
        'entity': change.entity,
        ...(jsonDecode(change.fields) as Map).map(
          (key, value) => MapEntry(key as String, (value as Map)['value']),
        ),
      },
  ];
}

Future<AppDatabase> _open(
  WidgetTester tester,
  RepairFakes fakes, {
  String location = '/repairs',
  Portal portal = Portal.landlord,
}) async {
  setScreenSize(tester, phoneSize);
  final database = (await tester.runAsync(repairsDatabase))!;
  addTearDown(database.close);
  for (final notification in fakes.inbox) {
    await tester.runAsync(
      () => database.into(database.notifications).insert(notification),
    );
  }
  await tester.pumpWidget(
    repairsApp(database, fakes, location: location, portal: portal),
  );
  await tester.pumpAndSettle();
  return database;
}

void main() {
  propertyTest('open repairs come first, the most urgent at the top', (
    tester,
  ) async {
    await _open(tester, RepairFakes());

    final emergency = tester.getTopLeft(find.text('Water and plumbing'));
    final gate = tester.getTopLeft(find.text('Security'));
    expect(emergency.dy < gate.dy, isTrue);
    expect(find.text('Electricity'), findsNothing);

    await tester.tap(find.text('Closed (1)'));
    await tester.pumpAndSettle();

    expect(find.text('Electricity'), findsOneWidget);
    expect(find.text('Water and plumbing'), findsNothing);
  });

  propertyTest('a problem in the common areas is reported offline', (
    tester,
  ) async {
    final database = await _open(tester, RepairFakes());

    await tester.tap(find.text('Report a problem'));
    await tester.pumpAndSettle();
    await _choose(tester, 'Building', 'Kigali Heights');
    await _choose(tester, 'What it is about', 'Security');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'What is wrong'),
      'The light on the stairs is out.',
    );
    await _tap(tester, find.text('Send'));

    expect(find.text('Reported by Aline Uwase'), findsOneWidget);
    expect(find.text('Kigali Heights · Common areas'), findsOneWidget);
    final change = (await _queued(tester, database)).single;
    expect(change['entity'], 'repair_requests');
    expect(change['building'], 'b1');
    expect(change.containsKey('unit'), isFalse);
  });

  propertyTest('a worker from outside is assigned, then the work is done', (
    tester,
  ) async {
    final database = await _open(
      tester,
      RepairFakes(),
      location: '/repairs/r1',
    );

    await _tap(tester, find.widgetWithText(FilledButton, 'Assign'));
    await tester.tap(find.text('Someone from outside'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Name'),
      'Claude the plumber',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Assign').last);
    await tester.pumpAndSettle();

    expect(find.text('Assigned'), findsOneWidget);
    await _tap(tester, find.widgetWithText(OutlinedButton, 'Mark done'));
    await tester.enterText(find.byType(TextFormField).last, 'New washer.');
    await tester.tap(find.widgetWithText(FilledButton, 'Mark done').last);
    await tester.pumpAndSettle();

    expect(find.text('Done'), findsOneWidget);
    final queued = await _queued(tester, database);
    expect([for (final change in queued) change['kind']], ['assigned', 'done']);
    expect(queued.first['worker_name'], 'Claude the plumber');
    expect(queued.last['note'], 'New washer.');
  });

  propertyTest('an owner records a cost and reverses it', (tester) async {
    final database = await _open(
      tester,
      RepairFakes(),
      location: '/repairs/r1',
    );

    await _tap(tester, find.text('Record a cost'));
    await tester.enterText(find.byType(TextFormField).first, '25000');
    await tester.tap(find.text('Cash'));
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Save'));

    await _tap(tester, find.byType(MoneyRecordTile));
    await tester.enterText(find.byType(TextFormField).last, 'Wrong amount');
    await tester.tap(find.widgetWithText(FilledButton, 'Reverse'));
    await tester.pumpAndSettle();

    expect(find.text('Reversed'), findsOneWidget);
    final queued = await _queued(tester, database);
    expect(queued.first['amount'], {'amount': '25000.00', 'currency': 'RWF'});
    expect(queued.last['reason'], 'Wrong amount');
  });

  propertyTest('staff see no costs; unread news are marked and read', (
    tester,
  ) async {
    final fakes = RepairFakes()
      ..inbox = const [
        LocalNotification(
          id: 'n1',
          kind: 'repair_assigned',
          category: 'repairs',
          details: '{}',
          targetEntity: 'repair_requests',
          targetId: 'r2',
          createdAt: 0,
        ),
      ];
    final database = await _open(
      tester,
      fakes,
      location: '/work',
      portal: Portal.staff,
    );
    // Staff find repairs in My work, beside their tasks.
    await tester.tap(find.textContaining('Repairs ('));
    await tester.pumpAndSettle();

    final gate = find.widgetWithText(RepairTile, 'Security');
    expect(tester.widget<RepairTile>(gate).unread, isTrue);

    await tester.tap(gate);
    await tester.pumpAndSettle();

    expect(find.text('Costs'), findsNothing);
    expect((await _queued(tester, database)).single['entity'], 'notifications');
  });
}
