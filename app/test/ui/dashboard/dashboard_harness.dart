import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/catalogue/sample_map_engine.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/lease.dart';
import 'package:pms/data/models/money.dart';
import 'package:pms/data/models/report.dart';
import 'package:pms/data/repositories/expense_repository.dart';
import 'package:pms/data/services/file_sharer.dart';
import 'package:pms/data/services/report_api.dart';
import 'package:pms/data/services/sync_api.dart';
import 'package:pms/l10n/app_localization_delegates.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/routing/portal_router.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/core/themes/app_theme.dart';
import 'package:pms/ui/core/ui/maps/map_engine.dart';

import '../money/billing_harness.dart';
import '../tasks/team_harness.dart';

const _rwf = 'RWF';

/// [teamDatabase] with money: Aline's rent of last month (due on the 5th)
/// partly paid this month (RWF 100,000 of 150,000, so RWF 50,000 late), and
/// this month's rent due on its last day, unpaid. Paid out this month: staff
/// wages of RWF 80,000 for every building (e1), and a cleaning cost of RWF
/// 10,000 at Kigali Heights (e2), reversed (e3).
Future<AppDatabase> dashboardDatabase() async {
  final database = await teamDatabase();
  final now = DateTime.now();
  final firstOfMonth = DateTime(now.year, now.month);
  final lastOfMonth = DateTime(now.year, now.month + 1, 0);
  final lastMonth = DateTime(now.year, now.month - 1, 5);
  final made = now.millisecondsSinceEpoch;
  InvoicesCompanion rent(String id, DateTime due) => InvoicesCompanion.insert(
    id: id,
    organisationId: 'org-1',
    leaseId: 'l1',
    kind: 'rent',
    amount: '150000.00',
    currency: _rwf,
    issueDate: dateText(due.subtract(const Duration(days: 15))),
    dueDate: dateText(due),
    periodStart: Value(dateText(due)),
    periodEnd: Value(dateText(due.add(const Duration(days: 29)))),
    createdAt: due.millisecondsSinceEpoch,
  );
  ExpensesCompanion expense(
    String id,
    String category,
    String amount, {
    String? buildingId,
    String? reverses,
  }) => ExpensesCompanion.insert(
    id: id,
    organisationId: 'org-1',
    buildingId: Value(buildingId),
    category: category,
    amount: amount,
    currency: _rwf,
    paidOn: dateText(firstOfMonth),
    method: 'cash',
    paidTo: Value(category == 'staff' ? 'Jean Staff' : ''),
    reverses: Value(reverses),
    reason: Value(reverses == null ? '' : 'Typed twice'),
    madeAt: Value(made),
    createdAt: made,
  );
  await database.batch((batch) {
    batch
      ..insertAll(database.invoices, [
        rent('i1', lastMonth),
        rent('i2', lastOfMonth),
      ])
      ..insert(
        database.payments,
        PaymentsCompanion.insert(
          id: 'p1',
          organisationId: 'org-1',
          leaseId: 'l1',
          amount: '100000.00',
          currency: _rwf,
          paidOn: dateText(firstOfMonth),
          method: 'mobile_money',
          madeAt: Value(made),
          createdAt: made,
        ),
      )
      ..insertAll(database.expenses, [
        expense('e1', 'staff', '80000.00'),
        expense('e2', 'cleaning', '10000.00', buildingId: 'b1'),
        expense('e3', 'cleaning', '10000.00', buildingId: 'b1', reverses: 'e2'),
      ]);
  });
  return database;
}

/// Answers reports from [report] and serves a tiny PDF, recording each call.
class FakeReportApi implements ReportApi {
  final calls = <String>[];

  IncomeExpensesReport report = const IncomeExpensesReport(
    charged: [(name: 'rent', amount: Money(15000000, _rwf))],
    chargedTotal: Money(15000000, _rwf),
    received: Money(10000000, _rwf),
    paidOut: [(name: 'staff', amount: Money(8000000, _rwf))],
    paidOutTotal: Money(8000000, _rwf),
    net: Money(2000000, _rwf),
  );

  String _asked(String what, ReportPeriod period, String? buildingId) =>
      '$what:${dateText(period.start)}:${dateText(period.end)}'
      ':${buildingId ?? 'all'}';

  @override
  Future<IncomeExpensesReport> incomeExpenses(
    String organisationId,
    ReportPeriod period, {
    String? buildingId,
  }) async {
    calls.add(_asked('report', period, buildingId));
    return report;
  }

  @override
  Future<Uint8List> statementPdf(
    String organisationId,
    ReportPeriod period, {
    String? buildingId,
  }) async {
    calls.add(_asked('statement', period, buildingId));
    return Uint8List.fromList([37, 80, 68, 70]);
  }

  @override
  Future<Json> uploadExpensePhoto(
    String organisationId, {
    required String expenseId,
    required List<int> bytes,
    required String idempotencyKey,
  }) async {
    calls.add('upload:$expenseId');
    return {
      'id': 'ph1',
      'organisation': organisationId,
      'expense': expenseId,
      'width': 1600,
      'height': 1200,
      'position': 0,
    };
  }

  @override
  Future<void> deleteExpensePhoto(
    String organisationId,
    String photoId,
  ) async => calls.add('delete:$photoId');
}

class DashboardFakes extends TeamFakes {
  final reports = FakeReportApi();
  final shared = FakeFileSharer();

  List<Override> dashboardOverrides(
    AppDatabase database, {
    bool owner = true,
  }) => [
    ...teamOverrides(database, owner: owner),
    reportApiProvider.overrideWithValue(reports),
    fileSharerProvider.overrideWithValue(shared),
    expensePhotoRepositoryProvider.overrideWithValue(
      ExpensePhotoRepository(database, reports),
    ),
  ];
}

/// The [portal] at [location], run by an owner ([owner]) or by a manager.
Widget dashboardApp(
  AppDatabase database,
  DashboardFakes fakes, {
  String location = '/home',
  Portal portal = Portal.landlord,
  bool owner = true,
  Locale locale = const Locale('en'),
}) {
  final router = buildPortalRouter(
    portal,
    organisationId: 'org-1',
    canManageProperties: portal == Portal.landlord,
  )..go(location);
  return ProviderScope(
    overrides: fakes.dashboardOverrides(database, owner: owner),
    child: MapEngineScope(
      engine: const SampleMapEngine(),
      child: MaterialApp.router(
        routerConfig: router,
        debugShowCheckedModeBanner: false,
        theme: appLightTheme,
        locale: locale,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
}
