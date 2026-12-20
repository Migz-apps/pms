import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/catalogue/notification_samples.dart';
import 'package:pms/ui/core/themes/dimensions.dart';

import 'golden_screen.dart';

const _sheetSize = Size(390, 640);

Widget _sheet() => Scaffold(
  body: ListView(
    padding: const EdgeInsets.all(Spacing.lg),
    children: const [NotificationSampleContent()],
  ),
);

// Fails when a notification component's look changes. After an intended
// change, regenerate with `flutter test --update-goldens --tags golden` and
// review the new images.
void main() {
  unawaited(
    goldenTest(
      'notification components look as approved',
      fileName: 'notification_components',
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
