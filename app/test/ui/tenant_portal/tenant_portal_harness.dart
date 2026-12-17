import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/late_fee.dart';
import 'package:pms/data/models/lease.dart';
import 'package:pms/data/models/money.dart';
import 'package:pms/data/models/tenant_billing.dart';
import 'package:pms/data/models/tenant_lease.dart';
import 'package:pms/data/services/billing_api.dart';
import 'package:pms/data/services/file_sharer.dart';
import 'package:pms/l10n/app_localization_delegates.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/routing/portal_router.dart';
import 'package:pms/ui/core/shell/portal.dart';
import 'package:pms/ui/core/themes/app_theme.dart';

import '../money/billing_harness.dart';
import '../tenants/tenancy_harness.dart';

/// A lease as the tenant reads it, with [id] starting on [start].
TenantLease tenantLease({
  String id = 'l1',
  String unit = 'A1',
  DateTime? start,
  DateTime? endedOn,
  bool confirmed = true,
  List<LocalDepositEntry> deposit = const [],
}) => TenantLease(
  id: id,
  organisationId: 'org-1',
  organisationName: 'Kigali Homes',
  unit: unit,
  building: 'Kigali Heights',
  address: 'KG 7 Ave',
  landmark: '',
  startDate: start ?? DateTime(2026),
  endedOn: endedOn,
  rent: const Money(15000000, 'RWF'),
  period: RentPeriod.monthly,
  dueDay: 5,
  acknowledged: confirmed,
  documents: const [],
  deposit: const Money(30000000, 'RWF'),
  lateFee: const LateFee(
    kind: LateFeeKind.percent,
    graceDays: 3,
    percent: '5.00',
  ),
  depositEntries: deposit,
);

Map<String, Object?> _money(String amount) => {
  'amount': amount,
  'currency': 'RWF',
};

Map<String, Object?> _invoice(
  String id,
  String number,
  String due, {
  String kind = 'rent',
  String amount = '150000.00',
  String note = '',
  String? reversedBecause,
}) => {
  'id': id,
  'organisation': 'org-1',
  'lease': 'l1',
  'kind': kind,
  'number': number,
  'amount': _money(amount),
  'issue_date': due,
  'due_date': due,
  'period_start': kind == 'rent' ? due : null,
  'period_end': null,
  'note': note,
  'credits': null,
  'late_fee_for': null,
  'created_at': '${due}T08:00:00Z',
  'reversal': reversedBecause == null
      ? null
      : {'id': 'rv-$id', 'reason': reversedBecause, 'reversed_on': due},
};

Map<String, Object?> _payment(
  String id,
  String amount,
  String paidOn,
  String method,
  String receipt,
) => {
  'id': id,
  'organisation': 'org-1',
  'lease': 'l1',
  'amount': _money(amount),
  'paid_on': paidOn,
  'method': method,
  'reference': method == 'mobile_money' ? 'MP1' : '',
  'channel': 'by_hand',
  'created_at': '${paidOn}T08:00:00Z',
  'receipt': {
    'id': 'r-$id',
    'number': receipt,
    'balance_after': _money('0.00'),
    'issued_on': paidOn,
  },
  'reversal': null,
};

/// As the server sends it, oldest first. January's rent is paid; February's
/// is late and partly paid; water is due far ahead; a charge was reversed.
/// Still owed: RWF 105,000, of which RWF 100,000 late since 05/02/2026.
final Map<String, Object?> billingJson = {
  'invoices': [
    _invoice('i1', 'INV-2026-000001', '2026-01-05'),
    _invoice(
      'i4',
      'INV-2026-000003',
      '2026-01-20',
      kind: 'other',
      amount: '20000.00',
      note: 'Key',
      reversedBecause: 'Charged twice',
    ),
    _invoice('i2', 'INV-2026-000002', '2026-02-05'),
    _invoice(
      'i3',
      'INV-2099-000001',
      '2099-01-10',
      kind: 'utilities',
      amount: '5000.00',
    ),
  ],
  'payments': [
    _payment('p1', '150000.00', '2026-01-06', 'mobile_money', 'RCT-2026-1'),
    _payment('p2', '50000.00', '2026-02-10', 'cash', 'RCT-2026-2'),
  ],
};

/// The billing API, failing with [error] when set.
class TenantBillingApi extends FakeBillingApi {
  DioException? error;

  @override
  Future<TenantBilling> myBilling(String organisationId) {
    if (error case final error?) return Future.error(error);
    return super.myBilling(organisationId);
  }
}

class TenantPortalFakes extends TenancyFakes {
  final billing = TenantBillingApi();
  final sharer = FakeFileSharer();
}

/// The tenant portal at [location], with the real router.
Widget tenantPortalApp(
  AppDatabase database,
  TenantPortalFakes fakes, {
  String location = '/payments',
  Locale locale = const Locale('en'),
}) {
  final router = buildPortalRouter(Portal.tenant, organisationId: 'org-1')
    ..go(location);
  return ProviderScope(
    overrides: [
      ...fakes.overrides(database),
      billingApiProvider.overrideWithValue(fakes.billing),
      fileSharerProvider.overrideWithValue(fakes.sharer),
    ],
    child: MaterialApp.router(
      routerConfig: router,
      debugShowCheckedModeBanner: false,
      theme: appLightTheme,
      locale: locale,
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
}
