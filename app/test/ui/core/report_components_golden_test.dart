import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/catalogue/report_samples.dart';
import 'package:pms/ui/core/themes/dimensions.dart';

import 'golden_screen.dart';

const _sheetSize = Size(390, 760);

Widget _sheet() => Scaffold(
  body: ListView(
    padding: const EdgeInsets.all(Spacing.lg),
    children: const [ReportSampleContent()],
  ),
);

// Fails when a dashboard or report component's look changes. After an intended
// change, regenerate with `flutter test --update-goldens --tags golden` and
// review the new images.
void main() {
  unawaited(
    goldenTest(
      'dashboard and report components look as approved',
      fileName: 'report_components',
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
