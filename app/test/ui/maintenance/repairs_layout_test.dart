import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/l10n/app_languages.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/shell/portal.dart';

import '../core/test_app.dart';
import '../properties/property_harness.dart';
import '../tenant_portal/tenant_portal_harness.dart';
import 'repair_harness.dart';

// A small phone with the largest text size Android offers: if a page does
// not fit, Flutter reports an overflow and the test fails.
const _smallPhone = Size(360, 640);
const _largestText = 2.0;

typedef _Steps = List<String> Function(AppLocalizations texts);

/// Each page: its portal, where it starts, and what to tap to reach it.
final Map<String, (Portal, String, _Steps)> _pages = {
  'repairs': (Portal.landlord, '/repairs', (t) => []),
  'closed repairs': (Portal.landlord, '/repairs', (t) => [t.repairsClosed(1)]),
  'repair': (Portal.landlord, '/repairs/r1', (t) => []),
  'report form': (Portal.landlord, '/repairs', (t) => [t.repairReport]),
  'cost form': (Portal.landlord, '/repairs/r1', (t) => [t.repairCostRecord]),
  'assign': (Portal.landlord, '/repairs/r1', (t) => [t.repairActionAssign]),
  'staff repair': (Portal.staff, '/work/repairs/r2', (t) => []),
  'tenant repairs': (Portal.tenant, '/repairs', (t) => []),
  'tenant repair': (Portal.tenant, '/repairs/t-r1', (t) => []),
  'tenant confirms': (
    Portal.tenant,
    '/repairs/t-r1',
    (t) => [t.repairActionConfirm],
  ),
  'tenant report form': (Portal.tenant, '/repairs', (t) => [t.repairReport]),
  'tenant home': (Portal.tenant, '/home', (t) => []),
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
    for (final MapEntry(key: name, value: (portal, location, steps))
        in _pages.entries) {
      propertyTest('$name fits a small phone with large text ($code)', (
        tester,
      ) async {
        setScreenSize(tester, _smallPhone);
        tester.platformDispatcher.textScaleFactorTestValue = _largestText;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final database = await tester.runAsync(repairsDatabase);
        addTearDown(database!.close);
        final fakes = RepairFakes();
        fakes.api.leases = [tenantLease()];
        await tester.pumpWidget(
          repairsApp(
            database,
            fakes,
            location: location,
            portal: portal,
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
