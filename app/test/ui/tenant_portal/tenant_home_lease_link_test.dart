import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/tenant_billing.dart';
import 'package:pms/l10n/generated/app_localizations.dart';

import '../core/test_app.dart';
import '../properties/property_harness.dart';
import '../tenants/tenancy_harness.dart';
import 'tenant_portal_harness.dart';

final AppLocalizations _texts = lookupAppLocalizations(const Locale('en'));

void main() {
  late TenantPortalFakes fakes;

  setUp(() {
    fakes = TenantPortalFakes();
    fakes.billing.tenantBilling = TenantBilling.fromJson(billingJson);
  });

  Future<void> openHome(WidgetTester tester) async {
    setScreenSize(tester, phoneSize);
    final database = (await tester.runAsync(tenancyDatabase))!;
    addTearDown(database.close);
    await tester.pumpWidget(
      tenantPortalApp(database, fakes, location: '/home'),
    );
    await tester.pumpAndSettle();
  }

  Finder leaseLink() => find.widgetWithText(OutlinedButton, _texts.seeLease);

  propertyTest('Lease is one tap from Home once the lease is confirmed', (
    tester,
  ) async {
    fakes.api.leases = [tenantLease()];
    await openHome(tester);

    expect(leaseLink(), findsOneWidget);
    await tester.tap(leaseLink());
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, _texts.navLease), findsOneWidget);
  });

  propertyTest('a lease to confirm keeps a single button to it', (
    tester,
  ) async {
    fakes.api.leases = [tenantLease(confirmed: false)];
    await openHome(tester);

    expect(leaseLink(), findsNothing);
    expect(find.text(_texts.seeLease), findsOneWidget);
  });
}
