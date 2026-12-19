import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/l10n/app_languages.dart';
import 'package:pms/l10n/generated/app_localizations.dart';

import '../core/test_app.dart';
import '../properties/property_harness.dart';
import '../tenants/tenancy_harness.dart';
import 'import_harness.dart';

// A small phone with the largest text size Android offers: if a page does
// not fit, Flutter reports an overflow and the test fails.
const _smallPhone = Size(360, 640);
const _largestText = 2.0;

typedef _Steps = List<String> Function(AppLocalizations texts);

/// Each page, and what to tap to reach it from the start of the import.
final Map<String, _Steps> _pages = {
  'start': (t) => [],
  'columns': (t) => [t.importFromFile],
  'review': (t) => [t.importFromFile, t.continueButton],
  'checked review': (t) => [t.importFromFile, t.continueButton, t.importCheck],
  'row with problems': (t) => [
    t.importFromFile,
    t.continueButton,
    t.importCheck,
    'Diane Ishimwe',
  ],
  'done': (t) => [
    t.importFromFile,
    t.continueButton,
    t.importCheck,
    t.importSave(2),
  ],
};

void main() {
  for (final language in appLanguages) {
    final texts = lookupAppLocalizations(language.locale);
    final code = language.locale.languageCode;
    for (final MapEntry(key: name, value: steps) in _pages.entries) {
      propertyTest('import $name fits a small phone with large text ($code)', (
        tester,
      ) async {
        setScreenSize(tester, _smallPhone);
        tester.platformDispatcher.textScaleFactorTestValue = _largestText;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final database = await tester.runAsync(tenancyDatabase);
        addTearDown(database!.close);
        final fakes = ImportFakes();
        if (name == 'row with problems') {
          fakes.api
            ..existingTenants = {2: 't1'}
            ..errors = {
              2: [
                {
                  'field': 'phone',
                  'code': 'tenant_exists',
                  'message': 'A tenant with this contact already exists.',
                },
                {'field': null, 'code': 'save_failed', 'message': 'Not saved.'},
              ],
            };
        }
        await tester.pumpWidget(
          importApp(database, fakes, locale: language.locale),
        );
        await tester.pumpAndSettle();
        for (final label in steps(texts)) {
          await tapAction(tester, label);
        }
      });
    }
  }
}
