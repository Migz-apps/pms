import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/catalogue/sample_map_engine.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/lease.dart';
import 'package:pms/data/models/tenant_billing.dart';
import 'package:pms/data/services/billing_api.dart';
import 'package:pms/data/services/file_sharer.dart';
import 'package:pms/l10n/app_localization_delegates.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/routing/portal_router.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/core/themes/app_theme.dart';
import 'package:pms/ui/core/ui/maps/map_engine.dart';
import 'package:pms/ui/tenants/tenancy_providers.dart';

import '../tenants/tenancy_harness.dart';

/// The rent of Aline's lease (l1).
const rent = '150000.00';

DateTime _monthsAgo(int months, [int day = 5]) {
  final now = DateTime.now();
  return DateTime(now.year, now.month - months, day);
}

/// [tenancyDatabase] with Aline billed for two months: the first paid (in
/// cash, with its receipt), the second late, partly paid yesterday by mobile
/// money (a payment the owner may still reverse, not synced yet).
Future<AppDatabase> billingDatabase() async {
  final database = await tenancyDatabase();
  final now = DateTime.now();
  final yesterday = now.subtract(const Duration(days: 1));
  InvoicesCompanion rentInvoice(String id, int monthsAgo, String number) =>
      InvoicesCompanion.insert(
        id: id,
        organisationId: 'org-1',
        leaseId: 'l1',
        kind: 'rent',
        number: Value(number),
        amount: rent,
        currency: 'RWF',
        issueDate: dateText(
          _monthsAgo(monthsAgo).subtract(const Duration(days: 15)),
        ),
        dueDate: dateText(_monthsAgo(monthsAgo)),
        periodStart: Value(dateText(_monthsAgo(monthsAgo))),
        periodEnd: Value(dateText(_monthsAgo(monthsAgo - 1, 4))),
        createdAt: monthsAgo,
      );
  await database.batch((batch) {
    batch
      ..insertAll(database.invoices, [
        rentInvoice('i1', 2, 'INV-2027-000001'),
        rentInvoice('i2', 1, 'INV-2027-000002'),
      ])
      ..insertAll(database.payments, [
        PaymentsCompanion.insert(
          id: 'p1',
          organisationId: 'org-1',
          leaseId: 'l1',
          amount: rent,
          currency: 'RWF',
          paidOn: dateText(_monthsAgo(2)),
          method: 'cash',
          madeAt: Value(_monthsAgo(2).millisecondsSinceEpoch),
          createdAt: 1,
        ),
        PaymentsCompanion.insert(
          id: 'p2',
          organisationId: 'org-1',
          leaseId: 'l1',
          amount: '50000.00',
          currency: 'RWF',
          paidOn: dateText(yesterday),
          method: 'mobile_money',
          reference: const Value('MP27010612'),
          madeAt: Value(yesterday.millisecondsSinceEpoch),
          createdAt: 2,
        ),
      ])
      ..insert(
        database.receipts,
        ReceiptsCompanion.insert(
          id: 'r1',
          organisationId: 'org-1',
          paymentId: 'p1',
          leaseId: 'l1',
          number: 'RCT-2027-000001',
          balanceAfter: '0.00',
          currency: 'RWF',
          issuedOn: dateText(_monthsAgo(2)),
        ),
      );
  });
  return database;
}

/// Serves a tiny PDF and records what was asked.
class FakeBillingApi implements BillingApi {
  final calls = <String>[];

  @override
  Future<Uint8List> receiptPdf(String organisationId, String receiptId) async {
    calls.add('pdf:$receiptId');
    return Uint8List.fromList([37, 80, 68, 70]);
  }

  /// What the signed-in tenant's landlord has billed; empty by default.
  TenantBilling tenantBilling = const TenantBilling(
    invoices: [],
    payments: [],
    receipts: {},
    reversals: {},
  );

  @override
  Future<TenantBilling> myBilling(String organisationId) async {
    calls.add('my-billing:$organisationId');
    return tenantBilling;
  }

  @override
  Future<Uint8List> myReceiptPdf(String receiptId) async {
    calls.add('my-pdf:$receiptId');
    return Uint8List.fromList([37, 80, 68, 70]);
  }
}

class FakeFileSharer implements FileSharer {
  final shared = <String>[];

  @override
  Future<void> sharePdf(Uint8List bytes, String filename) async =>
      shared.add(filename);
}

class BillingFakes extends TenancyFakes {
  final billing = FakeBillingApi();
  final sharer = FakeFileSharer();
}

/// The landlord portal at [location], run by an owner ([owner]) or by a
/// manager, who may not reverse money records.
Widget billingApp(
  AppDatabase database,
  BillingFakes fakes, {
  String location = '/money',
  bool owner = true,
  Locale locale = const Locale('en'),
}) {
  final router = buildPortalRouter(
    Portal.landlord,
    organisationId: 'org-1',
    canManageProperties: true,
  )..go(location);
  return ProviderScope(
    overrides: [
      ...fakes.overrides(database),
      billingApiProvider.overrideWithValue(fakes.billing),
      fileSharerProvider.overrideWithValue(fakes.sharer),
      canReverseMoneyProvider.overrideWithValue(owner),
    ],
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
