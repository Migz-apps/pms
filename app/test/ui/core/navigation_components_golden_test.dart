import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/catalogue/navigation_samples.dart';
import 'package:pms/ui/core/themes/dimensions.dart';

import 'golden_screen.dart';

const _sheetSize = Size(390, 700);

Widget _sheet() => const Scaffold(
  body: Padding(
    padding: EdgeInsets.all(Spacing.lg),
    child: NavigationSampleContent(),
  ),
);

// Fails when the sidebar's look changes. After an intended change, regenerate
// with `flutter test --update-goldens --tags golden` and review the new
// images.
void main() {
  unawaited(
    goldenTest(
      'the sidebar looks as approved',
      fileName: 'navigation_components',
      builder: () => GoldenTestGroup(
        columns: 2,
        children: [
          screenScenario('light', _sheet(), size: _sheetSize),
          screenScenario('dark', _sheet(), size: _sheetSize, dark: true),
        ],
      ),
    ),
  );
}
