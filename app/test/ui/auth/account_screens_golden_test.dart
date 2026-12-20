import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../core/golden_screen.dart';
import 'account_screens.dart';

// Fails when the look of a sign-in or account screen changes. After an
// intended change, regenerate with `flutter test --update-goldens --tags
// golden` and review the new images.
void main() {
  group('account screens', () {
    for (final name in ['sign in', 'welcome', 'settings', 'tenant requests']) {
      unawaited(
        goldenTest(
          '$name looks as approved',
          fileName: 'account_${name.replaceAll(' ', '_')}',
          builder: () => GoldenTestGroup(
            columns: 2,
            children: [
              for (final dark in [false, true])
                screenScenario(
                  'phone, ${dark ? 'dark' : 'light'}',
                  FutureBuilder(
                    future: signedInOverrides(),
                    builder: (context, overrides) => overrides.hasData
                        ? ProviderScope(
                            overrides: overrides.data!,
                            child: accountScreens[name]!(),
                          )
                        : const SizedBox(),
                  ),
                  size: goldenPhone,
                  dark: dark,
                ),
            ],
          ),
        ),
      );
    }
  });
}
