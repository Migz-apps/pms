import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/catalogue/catalogue_samples.dart';
import 'package:pms/catalogue/previews_pages.dart';
import 'package:pms/l10n/app_languages.dart';
import 'package:pms/ui/core/shell/portal.dart';

import 'test_app.dart';

// A small phone with the largest text size Android offers: if a template or
// shell does not fit, Flutter reports an overflow and the test fails.
const _smallPhone = Size(360, 640);
const _largestText = 2.0;

void main() {
  final screens = <String, Widget Function()>{
    for (final MapEntry(key: name, value: build) in templateSamples.entries)
      '$name template': build,
    for (final portal in Portal.values)
      '${portal.name} shell': () => ShellPreview(portal: portal),
  };

  for (final language in appLanguages) {
    for (final MapEntry(key: name, value: build) in screens.entries) {
      testWidgets('$name fits a small phone with large text '
          '(${language.locale.languageCode})', (tester) async {
        setScreenSize(tester, _smallPhone);
        tester.platformDispatcher.textScaleFactorTestValue = _largestText;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        await tester.pumpWidget(testApp(build(), locale: language.locale));
        await tester.pumpAndSettle();
      });
    }

    for (final MapEntry(key: name, value: build) in screens.entries) {
      testWidgets('$name fits a web screen (${language.locale.languageCode})', (
        tester,
      ) async {
        setScreenSize(tester, webSize);

        await tester.pumpWidget(testApp(build(), locale: language.locale));
        await tester.pumpAndSettle();
      });
    }
  }
}
