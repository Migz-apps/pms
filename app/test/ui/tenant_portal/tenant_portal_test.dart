import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/data/models/tenant_billing.dart';
import 'package:pms/l10n/generated/app_localizations.dart';

import '../core/test_app.dart';
import '../properties/property_harness.dart';
import '../tenants/tenancy_harness.dart';
import 'tenant_portal_harness.dart';

final AppLocalizations _texts = lookupAppLocalizations(const Locale('en'));

double _top(Finder finder) =>
    (finder.first.evaluate().single.renderObject! as RenderBox)
        .localToGlobal(Offset.zero)
        .dy;

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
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
  await tester.tap(finder.hitTestable());
  await tester.pumpAndSettle();
}

void main() {
  late TenantPortalFakes fakes;

  setUp(() {
    fakes = TenantPortalFakes();
    fakes.api.leases = [tenantLease()];
    fakes.billing.tenantBilling = TenantBilling.fromJson(billingJson);
  });

  Future<void> open(WidgetTester tester, String location) async {
    setScreenSize(tester, phoneSize);
    final database = (await tester.runAsync(tenancyDatabase))!;
    addTearDown(database.close);
    await tester.pumpWidget(
      tenantPortalApp(database, fakes, location: location),
    );
    await tester.pumpAndSettle();
  }

  propertyTest('what is unpaid comes first, oldest first', (tester) async {
    await open(tester, '/payments');

    expect(find.text('RWF 105,000'), findsOneWidget);
    expect(find.text(_texts.lateSince('05/02/2026')), findsOneWidget);
    expect(find.text(_texts.billingUnpaid(2)), findsOneWidget);
    final february = find.textContaining('INV-2026-000002');
    final water = find.textContaining('INV-2099-000001');
    expect(_top(february), lessThan(_top(water)));
    expect(find.textContaining('INV-2026-000001'), findsNothing);
    expect(find.text(_texts.paymentCash), findsNothing);
  });

  propertyTest('what is paid shows newest first, reversals with them', (
    tester,
  ) async {
    await open(tester, '/payments');

    await _tapVisible(tester, find.text(_texts.billingPaid(4)));

    final latest = find.text(_texts.paymentCash);
    final older = find.text(_texts.paymentMobileMoney);
    expect(_top(latest), lessThan(_top(older)));
    final reversed = find.textContaining('INV-2026-000003');
    final january = find.textContaining('INV-2026-000001');
    expect(_top(reversed), lessThan(_top(january)));
    expect(find.text(_texts.reversedBadge), findsOneWidget);
  });

  propertyTest('a payment opens with its receipt to open or share', (
    tester,
  ) async {
    await open(tester, '/payments');
    await _tapVisible(tester, find.text(_texts.billingPaid(4)));

    await _tapVisible(tester, find.text(_texts.paymentMobileMoney));
    expect(find.text('RCT-2026-1'), findsOneWidget);
    expect(find.text('MP1'), findsOneWidget);
    await _tapVisible(tester, find.text(_texts.shareReceipt));

    expect(fakes.billing.calls, contains('my-pdf:r-p1'));
    expect(fakes.sharer.shared, ['RCT-2026-1.pdf']);
  });

  propertyTest('several leases are listed oldest first', (tester) async {
    fakes.api.leases = [
      // The server sends the newest first.
      tenantLease(id: 'l2', unit: 'B2', start: DateTime(2026, 6)),
      tenantLease(endedOn: DateTime(2026, 5, 31)),
    ];
    await open(tester, '/payments');

    expect(
      _top(find.text('Kigali Heights · A1')),
      lessThan(_top(find.text('Kigali Heights · B2'))),
    );
    await tester.tap(find.text('Kigali Heights · A1'));
    await tester.pumpAndSettle();

    expect(find.text(_texts.billingUnpaid(2)), findsOneWidget);
  });

  propertyTest('Home sums up the money and asks to confirm the lease', (
    tester,
  ) async {
    fakes.api.leases = [tenantLease(confirmed: false)];
    await open(tester, '/home');

    expect(find.text('RWF 105,000'), findsOneWidget);
    expect(find.text('RWF 100,000'), findsOneWidget);
    expect(find.text(_texts.nextCharge('10/01/2099')), findsOneWidget);
    await tester.tap(find.text(_texts.seeLease));
    await tester.pumpAndSettle();

    expect(find.text(_texts.confirmLease), findsWidgets);
  });

  propertyTest('nothing charged yet', (tester) async {
    fakes.billing.tenantBilling = const TenantBilling(
      invoices: [],
      payments: [],
      receipts: {},
      reversals: {},
    );
    await open(tester, '/payments');

    expect(find.text(_texts.tenantNothingBilled), findsOneWidget);
  });

  propertyTest('without a connection the page offers to try again', (
    tester,
  ) async {
    fakes.billing.error = offline('/api/v1/my-billing');
    await open(tester, '/payments');
    expect(find.text(_texts.retry), findsOneWidget);

    fakes.billing.error = null;
    await tester.tap(find.text(_texts.retry));
    await tester.pumpAndSettle();

    expect(find.text(_texts.billingUnpaid(2)), findsOneWidget);
  });

  propertyTest('the lease shows its late fee and the deposit held', (
    tester,
  ) async {
    fakes.api.leases = [
      tenantLease(
        deposit: const [
          LocalDepositEntry(
            id: 'd1',
            organisationId: 'org-1',
            leaseId: 'l1',
            kind: 'received',
            amount: '300000.00',
            currency: 'RWF',
            entryDate: '2026-01-01',
            reason: '',
          ),
          LocalDepositEntry(
            id: 'd2',
            organisationId: 'org-1',
            leaseId: 'l1',
            kind: 'deduction',
            amount: '20000.00',
            currency: 'RWF',
            entryDate: '2026-06-01',
            reason: 'Broken window',
          ),
        ],
      ),
    ];
    await open(tester, '/lease');

    expect(find.text(_texts.lateFee), findsOneWidget);
    await tester.scrollUntilVisible(find.text('RWF 280,000'), 200);
    expect(find.textContaining('Broken window'), findsOneWidget);
  });
}
