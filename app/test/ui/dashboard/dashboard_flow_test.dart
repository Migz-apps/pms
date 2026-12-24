import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/lease.dart';
import 'package:pms/data/models/report.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/core/ui/attention_list.dart';
import 'package:pms/ui/core/ui/unit_status_tile.dart';

import '../core/test_app.dart';
import '../properties/property_harness.dart';
import 'dashboard_harness.dart';

final AppLocalizations _texts = lookupAppLocalizations(const Locale('en'));

Future<(AppDatabase, DashboardFakes)> _open(
  WidgetTester tester, {
  String location = '/home',
  Portal portal = Portal.landlord,
}) async {
  setScreenSize(tester, phoneSize);
  final database = (await tester.runAsync(dashboardDatabase))!;
  addTearDown(database.close);
  final fakes = DashboardFakes();
  await tester.pumpWidget(
    dashboardApp(database, fakes, location: location, portal: portal),
  );
  await tester.pumpAndSettle();
  return (database, fakes);
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder.hitTestable(),
    200,
    scrollable: find
        .byWidgetPredicate(
          (widget) =>
              widget is Scrollable &&
              widget.axisDirection == AxisDirection.down,
        )
        .first,
  );
  await tester.tap(finder.hitTestable().first);
  await tester.pumpAndSettle();
}

void main() {
  propertyTest("home shows this month's rent, what is late and the units let", (
    tester,
  ) async {
    await _open(tester);

    expect(find.text(_texts.dashboardDueThisMonth), findsOneWidget);
    expect(find.text('RWF 150,000'), findsOneWidget);
    expect(
      find.textContaining(_texts.dashboardPaidOf('RWF 0')),
      findsOneWidget,
    );
    expect(
      find.textContaining(_texts.dashboardReceived('RWF 100,000')),
      findsOneWidget,
    );
    expect(find.text('RWF 50,000'), findsOneWidget);
    expect(find.text(_texts.dashboardLetOf(1, 2)), findsOneWidget);
  });

  propertyTest('what needs attention comes most urgent first', (tester) async {
    await _open(tester);

    final list = tester.widget<AttentionList>(find.byType(AttentionList));
    expect(
      [for (final item in list.items) item.icon],
      [
        Icons.error_outline,
        Icons.build_outlined,
        Icons.task_alt,
        Icons.event_busy_outlined,
      ],
    );
    expect(list.items.first.title, 'Aline Uwase · Kigali Heights · A1');
  });

  propertyTest('a building opens on its units by status', (tester) async {
    await _open(tester);

    expect(find.text('${_texts.rentLate} · 1'), findsOneWidget);
    expect(find.text('${_texts.rentVacant} · 1'), findsOneWidget);
    await _tap(tester, find.text('Kigali Heights'));

    final tiles = tester.widgetList<UnitStatusTile>(
      find.byType(UnitStatusTile),
    );
    expect(
      {for (final tile in tiles) tile.name: tile.detail},
      {'A1': 'Aline Uwase', 'Shop 1': isNot('Aline Uwase')},
    );
    expect(find.text(_texts.rentLate), findsOneWidget);
    expect(find.text(_texts.rentVacant), findsOneWidget);
  });

  propertyTest('staff see who rents each unit but never the rent', (
    tester,
  ) async {
    await _open(tester, location: '/buildings/b1', portal: Portal.staff);

    expect(find.byType(UnitStatusTile), findsNWidgets(2));
    expect(find.text(_texts.unitLet), findsOneWidget);
    expect(find.text(_texts.rentLate), findsNothing);
  });

  propertyTest('money paid out this month leads to the expenses', (
    tester,
  ) async {
    await _open(tester, location: '/money');

    expect(find.text(_texts.moneyPaidOutThisMonth), findsOneWidget);
    expect(find.text('RWF 80,000'), findsOneWidget);
    await _tap(tester, find.text(_texts.seeExpenses));

    expect(find.text('Jean Staff'), findsOneWidget);
    expect(find.text(_texts.reversedBadge), findsOneWidget);
  });

  propertyTest('expenses narrow by category', (tester) async {
    await _open(tester, location: '/expenses');

    await tester.tap(find.text(_texts.allCategories));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_texts.expenseCategoryStaff).last);
    await tester.pumpAndSettle();

    expect(find.text('Jean Staff'), findsOneWidget);
    expect(find.text(_texts.reversedBadge), findsNothing);
  });

  propertyTest('a cost of every building is recorded offline', (tester) async {
    final (database, _) = await _open(tester, location: '/expenses');

    await tester.tap(find.text(_texts.recordExpense));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_texts.expenseCategoryInsurance));
    await tester.enterText(
      find.widgetWithText(TextFormField, _texts.chargeAmount),
      '45000',
    );
    await _tap(tester, find.text(_texts.paymentBank));
    await _tap(tester, find.text(_texts.save));

    final queued = await tester.runAsync(
      () => database.select(database.outbox).get(),
    );
    final fields = jsonDecode(queued!.single.fields) as Map<String, dynamic>;
    expect(queued.single.entity, 'expenses');
    expect(fields['category'], {'value': 'insurance'});
    expect(fields['building'], {'value': null});
    expect(fields['amount'], {
      'value': {'amount': '45000.00', 'currency': 'RWF'},
    });
  });

  propertyTest('an expense shows its place, receipt photos and reversal', (
    tester,
  ) async {
    await _open(tester, location: '/expenses/e2');

    expect(find.text('Kigali Heights'), findsOneWidget);
    expect(find.text(_texts.expenseReceiptPhotos), findsOneWidget);
    expect(find.text(_texts.reversedBadge), findsWidgets);
    expect(find.text(_texts.depositReverse), findsNothing);
  });

  propertyTest('reports ask the server for the chosen period', (tester) async {
    final (_, fakes) = await _open(tester, location: '/reports');
    final last = PeriodPreset.lastMonth.on(DateTime.now())!;

    expect(find.text(_texts.reportCharged), findsOneWidget);
    expect(find.text('RWF 20,000'), findsOneWidget);
    await tester.tap(find.text(_texts.periodLastMonth));
    await tester.pumpAndSettle();

    expect(
      fakes.reports.calls.last,
      'report:${dateText(last.start)}:${dateText(last.end)}:all',
    );
  });

  propertyTest('the statement of the same choice is shared as a PDF', (
    tester,
  ) async {
    final (_, fakes) = await _open(tester, location: '/reports');
    final month = PeriodPreset.thisMonth.on(DateTime.now())!;

    await _tap(tester, find.text(_texts.statementShare));

    expect(fakes.reports.calls.last, startsWith('statement:'));
    expect(fakes.shared.shared, [
      'statement-${dateText(month.start)}-${dateText(month.end)}.pdf',
    ]);
  });
}
