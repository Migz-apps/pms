import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/tenant_billing.dart';

import '../core/test_app.dart';
import '../properties/property_harness.dart';
import '../tenants/tenancy_harness.dart';
import 'tenant_portal_harness.dart';

/// Each online page of the tenant portal, by its address.
const _pages = ['/home', '/payments', '/lease'];

void main() {
  for (final location in _pages) {
    propertyTest('$location reloads when pulled down', (tester) async {
      setScreenSize(tester, phoneSize);
      final database = await tester.runAsync(tenancyDatabase);
      addTearDown(database!.close);
      final fakes = TenantPortalFakes();
      fakes.api.leases = [tenantLease()];
      fakes.billing.tenantBilling = TenantBilling.fromJson(billingJson);
      await tester.pumpWidget(
        tenantPortalApp(database, fakes, location: location),
      );
      await tester.pumpAndSettle();
      expect(find.byTooltip('Refresh'), findsNothing);

      final loads = fakes.billing.calls.length;
      // The landlord moved the lease to another unit meanwhile.
      fakes.api.leases = [tenantLease(unit: 'C3')];
      await tester.fling(
        find.byType(Scrollable).first,
        const Offset(0, 400),
        1000,
      );
      await tester.pumpAndSettle();

      // Home and Payments load the billing again; the Lease page shows the
      // lease as it is now.
      if (location == '/lease') {
        expect(find.textContaining('C3'), findsWidgets);
      } else {
        expect(fakes.billing.calls.length, greaterThan(loads));
      }
      expect(find.byType(RefreshProgressIndicator), findsNothing);
    });
  }
}
