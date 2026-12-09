import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/l10n/app_languages.dart';

import '../core/test_app.dart';
import 'account_screens.dart';

// A small phone with the largest text size Android offers: if a screen does
// not fit, Flutter reports an overflow and the test fails.
const _smallPhone = Size(360, 640);
const _largestText = 2.0;

void main() {
  for (final language in appLanguages) {
    for (final MapEntry(key: name, value: build) in accountScreens.entries) {
      testWidgets('$name fits a small phone with large text '
          '(${language.locale.languageCode})', (tester) async {
        setScreenSize(tester, _smallPhone);
        tester.platformDispatcher.textScaleFactorTestValue = _largestText;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final overrides = await signedInOverrides();

        await tester.pumpWidget(
          ProviderScope(
            overrides: overrides,
            child: testApp(build(), locale: language.locale),
          ),
        );
        await tester.pumpAndSettle();
      });
    }
  }
}
