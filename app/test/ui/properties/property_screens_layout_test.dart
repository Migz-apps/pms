import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/l10n/app_languages.dart';
import 'package:pms/l10n/generated/app_localizations.dart';

import '../core/test_app.dart';
import 'property_harness.dart';

// A small phone with the largest text size Android offers: if a page does
// not fit, Flutter reports an overflow and the test fails.
const _smallPhone = Size(360, 640);
const _largestText = 2.0;

/// The forms, opened from the pages they belong to: (page, how to open it).
final Map<String, (String, List<String> Function(AppLocalizations))> _forms = {
  'building form': ('/properties', (AppLocalizations t) => [t.addBuilding]),
  'unit form': ('/properties/b1', (AppLocalizations t) => [t.addUnit]),
  // Edit the building, then its location.
  'location page': (
    '/properties/b1',
    (AppLocalizations t) => [t.edit, t.change],
  ),
};

// The page's own scroll area, not a text field's.
final Finder _pageScroll = find
    .byWidgetPredicate(
      (widget) =>
          widget is Scrollable && widget.axisDirection == AxisDirection.down,
    )
    .first;

void main() {
  Future<void> show(WidgetTester tester, String location, Locale locale) async {
    setScreenSize(tester, _smallPhone);
    tester.platformDispatcher.textScaleFactorTestValue = _largestText;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final database = await tester.runAsync(seededDatabase);
    addTearDown(database!.close);
    await tester.pumpWidget(
      propertiesApp(
        database,
        PropertyFakes(),
        location: location,
        locale: locale,
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final language in appLanguages) {
    final code = language.locale.languageCode;
    for (final MapEntry(key: name, value: location)
        in propertyLocations.entries) {
      propertyTest('$name fits a small phone with large text ($code)', (
        tester,
      ) async {
        await show(tester, location, language.locale);
      });
    }
  }

  for (final language in appLanguages) {
    final texts = lookupAppLocalizations(language.locale);
    final code = language.locale.languageCode;
    for (final MapEntry(key: name, value: (location, steps))
        in _forms.entries) {
      propertyTest('$name fits a small phone with large text ($code)', (
        tester,
      ) async {
        await show(tester, location, language.locale);
        for (final label in steps(texts)) {
          final button = find.byTooltip(label).evaluate().isNotEmpty
              ? find.byTooltip(label)
              : find.text(label);
          await tester.scrollUntilVisible(
            button.hitTestable(),
            200,
            scrollable: _pageScroll,
          );
          await tester.tap(button);
          await tester.pumpAndSettle();
        }
      });
    }
  }
}
