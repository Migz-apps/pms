import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/l10n/app_languages.dart';
import 'package:pms/l10n/generated/app_localizations.dart';

import '../core/test_app.dart';
import '../properties/property_harness.dart';
import 'billing_harness.dart';

// A small phone with the largest text size Android offers: if a page does
// not fit, Flutter reports an overflow and the test fails.
const _smallPhone = Size(360, 640);
const _largestText = 2.0;
const _unit = '/properties/b1/units/u1';

typedef _Steps = List<String> Function(AppLocalizations texts);

/// Each page: where it starts and what to tap to reach it.
final Map<String, (String, _Steps)> _pages = {
  'money': ('/money', (t) => []),
  'record payment': ('/money', (t) => [t.recordPayment]),
  'payment': ('/money', (t) => [t.paymentMobileMoney]),
  'reversal': ('/money', (t) => [t.paymentMobileMoney, t.depositReverse]),
  'lease billing': (_unit, (t) => ['Aline Uwase', t.billingTitle]),
  'add charge': (_unit, (t) => ['Aline Uwase', t.addCharge]),
  'late fee': (
    _unit,
    (t) => ['Aline Uwase', t.edit, t.lateFeeNone, t.lateFeeFixed],
  ),
};

// The page's own scroll area, not a text field's.
Finder _pageScroll() => find
    .byWidgetPredicate(
      (widget) =>
          widget is Scrollable && widget.axisDirection == AxisDirection.down,
    )
    .first;

/// A button by its tooltip, its text, or text it contains (a list row).
Finder _target(String label) {
  for (final finder in [
    find.byTooltip(label),
    find.text(label),
    find.textContaining(label),
  ]) {
    if (finder.evaluate().isNotEmpty) return finder.last;
  }
  // A list row not built yet: it appears once scrolled to.
  return find.textContaining(label);
}

void main() {
  for (final language in appLanguages) {
    final texts = lookupAppLocalizations(language.locale);
    final code = language.locale.languageCode;
    for (final MapEntry(key: name, value: (location, steps))
        in _pages.entries) {
      propertyTest('$name fits a small phone with large text ($code)', (
        tester,
      ) async {
        setScreenSize(tester, _smallPhone);
        tester.platformDispatcher.textScaleFactorTestValue = _largestText;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final database = await tester.runAsync(billingDatabase);
        addTearDown(database!.close);
        await tester.pumpWidget(
          billingApp(
            database,
            BillingFakes(),
            location: location,
            locale: language.locale,
          ),
        );
        await tester.pumpAndSettle();
        for (final label in steps(texts)) {
          final target = _target(label);
          if (find.byType(Dialog).evaluate().isEmpty &&
              find.byType(Overlay).evaluate().isNotEmpty &&
              target.hitTestable().evaluate().isEmpty) {
            await tester.scrollUntilVisible(
              target.hitTestable(),
              200,
              scrollable: _pageScroll(),
            );
          }
          await tester.tap(target.hitTestable().last);
          await tester.pumpAndSettle();
        }
      });
    }
  }
}
