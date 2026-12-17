import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/models/tenant_billing.dart';
import 'package:pms/l10n/app_languages.dart';
import 'package:pms/l10n/generated/app_localizations.dart';

import '../core/test_app.dart';
import '../properties/property_harness.dart';
import '../tenants/tenancy_harness.dart';
import 'tenant_portal_harness.dart';

// A small phone with the largest text size Android offers: if a page does
// not fit, Flutter reports an overflow and the test fails.
const _smallPhone = Size(360, 640);
const _largestText = 2.0;

typedef _Steps = List<String> Function(AppLocalizations texts);

/// Each page: where it starts, what to tap to reach it, and whether the
/// tenant has two leases with this landlord.
final Map<String, (String, _Steps, bool)> _pages = {
  'home': ('/home', (t) => [], false),
  'payments': ('/payments', (t) => [], false),
  'paid': ('/payments', (t) => [t.billingPaid(4)], false),
  'payment': (
    '/payments',
    (t) => [t.billingPaid(4), t.paymentMobileMoney],
    false,
  ),
  'leases with payments': ('/payments', (t) => [], true),
  'lease': ('/lease', (t) => [], false),
  'leases': ('/lease', (t) => [], true),
};

Finder _pageScroll() => find
    .byWidgetPredicate(
      (widget) =>
          widget is Scrollable && widget.axisDirection == AxisDirection.down,
    )
    .first;

void main() {
  for (final language in appLanguages) {
    final texts = lookupAppLocalizations(language.locale);
    final code = language.locale.languageCode;
    for (final MapEntry(key: name, value: (location, steps, two))
        in _pages.entries) {
      propertyTest('$name fits a small phone with large text ($code)', (
        tester,
      ) async {
        setScreenSize(tester, _smallPhone);
        tester.platformDispatcher.textScaleFactorTestValue = _largestText;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final database = await tester.runAsync(tenancyDatabase);
        addTearDown(database!.close);
        final fakes = TenantPortalFakes();
        fakes.api.leases = [
          if (two) tenantLease(id: 'l2', unit: 'B2', start: DateTime(2026, 6)),
          tenantLease(confirmed: false),
        ];
        fakes.billing.tenantBilling = TenantBilling.fromJson(billingJson);
        await tester.pumpWidget(
          tenantPortalApp(
            database,
            fakes,
            location: location,
            locale: language.locale,
          ),
        );
        await tester.pumpAndSettle();
        for (final label in steps(texts)) {
          final target = find.text(label);
          await tester.scrollUntilVisible(
            target.hitTestable(),
            200,
            scrollable: _pageScroll(),
          );
          await tester.tap(target.hitTestable().last);
          await tester.pumpAndSettle();
        }
      });
    }
  }
}
