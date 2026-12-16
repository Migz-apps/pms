import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/sync/outbox_repository.dart';

import '../core/test_app.dart';
import '../properties/property_harness.dart';
import 'reversal_harness.dart';
import 'tenancy_harness.dart';

void main() {
  late AppDatabase database;
  late TenancyFakes fakes;

  setUp(() async {
    database = await tenancyDatabase();
    fakes = TenancyFakes();
  });

  tearDown(() => database.close());

  /// The seeded deposit entry was made [age] ago.
  Future<void> madeAgo(WidgetTester tester, Duration age) => tester.runAsync(
    () => database
        .update(database.depositEntries)
        .write(
          DepositEntriesCompanion(
            madeAt: Value(DateTime.now().subtract(age).millisecondsSinceEpoch),
          ),
        ),
  );

  /// The lease page of the seeded lease, scrolled to its deposit.
  Future<void> openDeposit(WidgetTester tester, {required bool owner}) async {
    setScreenSize(tester, phoneSize);
    await tester.pumpWidget(reversalApp(database, fakes, owner: owner));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Aline Uwase'), 200);
    await tester.tap(find.text('Aline Uwase'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Record deposit').hitTestable(),
      200,
    );
  }

  Future<Map<String, Object?>> lastDepositChange() async {
    final changes = await OutboxRepository(database).pending(limit: 100);
    final change = changes.lastWhere(
      (change) => change.entity == 'deposit_entries',
    );
    return {
      for (final MapEntry(:key, :value)
          in (jsonDecode(change.fields) as Map<String, dynamic>).entries)
        key: (value as Map<String, dynamic>)['value'],
    };
  }

  propertyTest('an owner reverses a recent entry, which stays', (tester) async {
    await madeAgo(tester, const Duration(days: 2));
    await openDeposit(tester, owner: true);

    await tester.tap(find.byTooltip('Reverse'));
    await tester.pumpAndSettle();
    expect(find.text('Reverse this entry?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Reverse'));
    await tester.pumpAndSettle();
    expect(find.text('Say why this entry is reversed.'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Why it is reversed'),
      'Typed twice',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Reverse'));
    await tester.pumpAndSettle();

    final change = await tester.runAsync(lastDepositChange);
    expect(change, containsPair('kind', 'reversal'));
    expect(change, containsPair('reverses', 'd1'));
    expect(change, containsPair('reason', 'Typed twice'));
    expect(find.text('Reversed'), findsOneWidget);
    expect(find.textContaining('Typed twice'), findsOneWidget);
    expect(find.byTooltip('Reverse'), findsNothing);
  });

  propertyTest('only owners are offered a reversal', (tester) async {
    await madeAgo(tester, const Duration(days: 2));
    await openDeposit(tester, owner: false);

    expect(find.byTooltip('Reverse'), findsNothing);
    expect(find.textContaining('platform team'), findsNothing);
  });

  propertyTest('after 7 days the owner is told to ask the platform team', (
    tester,
  ) async {
    await madeAgo(tester, const Duration(days: 8));
    await openDeposit(tester, owner: true);

    expect(find.byTooltip('Reverse'), findsNothing);
    expect(
      find.textContaining('To reverse it now, ask the platform team.'),
      findsOneWidget,
    );
  });
}
