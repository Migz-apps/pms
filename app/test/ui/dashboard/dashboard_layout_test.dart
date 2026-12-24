import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/l10n/app_languages.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/shell/portal.dart';

import '../core/test_app.dart';
import '../properties/property_harness.dart';
import 'dashboard_harness.dart';

// A small phone with the largest text size Android offers: if a page does
// not fit, Flutter reports an overflow and the test fails.
const _smallPhone = Size(360, 640);
const _largestText = 2.0;

typedef _Steps = List<Finder> Function(AppLocalizations texts);

/// Each page: its portal, where it starts, and what to tap to reach it.
final Map<String, (Portal, String, _Steps)> _pages = {
  'home': (Portal.landlord, '/home', (t) => []),
  'money': (Portal.landlord, '/money', (t) => []),
  'building grid': (Portal.landlord, '/properties/b1', (t) => []),
  'staff building grid': (Portal.staff, '/buildings/b1', (t) => []),
  'expenses': (Portal.landlord, '/expenses', (t) => []),
  'expense form': (
    Portal.landlord,
    '/expenses',
    (t) => [find.text(t.recordExpense)],
  ),
  'expense': (Portal.landlord, '/expenses/e1', (t) => []),
  'reports': (Portal.landlord, '/reports', (t) => []),
};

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
        final database = await tester.runAsync(dashboardDatabase);
        addTearDown(database!.close);
        await tester.pumpWidget(
          dashboardApp(
            database,
            DashboardFakes(),
            location: location,
            portal: portal,
            locale: language.locale,
          ),
        );
        await tester.pumpAndSettle();
        for (final target in steps(texts)) {
          await tester.tap(target.hitTestable().last);
          await tester.pumpAndSettle();
        }
      });
    }
  }
}
