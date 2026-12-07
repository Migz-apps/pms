import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pms/catalogue/previews_pages.dart';
import 'package:pms/ui/core/shell/portal.dart';

import 'golden_screen.dart';

// Fails when a portal's navigation changes. After an intended change,
// regenerate with `flutter test --update-goldens` and review the new images.
void main() {
  group('portal shells', () {
    for (final portal in Portal.values) {
      unawaited(
        goldenTest(
          '${portal.name} shell looks as approved',
          fileName: 'shell_${portal.name}',
          builder: () => GoldenTestGroup(
            columns: 2,
            children: [
              screenScenario(
                'phone, light',
                ShellPreview(portal: portal),
                size: goldenPhone,
              ),
              screenScenario(
                'phone, dark',
                ShellPreview(portal: portal),
                size: goldenPhone,
                dark: true,
              ),
              screenScenario(
                'tablet, light',
                ShellPreview(portal: portal),
                size: goldenTablet,
              ),
              screenScenario(
                'web, light',
                ShellPreview(portal: portal),
                size: goldenWeb,
              ),
            ],
          ),
        ),
      );
    }
  });
}
