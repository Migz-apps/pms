import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pms/catalogue/catalogue_samples.dart';

import 'golden_screen.dart';

// Fails when a template's look changes. After an intended change, regenerate
// with `flutter test --update-goldens` and review the new images.
void main() {
  group('page templates', () {
    for (final MapEntry(key: name, value: build) in templateSamples.entries) {
      unawaited(
        goldenTest(
          '$name template looks as approved',
          fileName: 'template_${name.toLowerCase()}',
          builder: () => GoldenTestGroup(
            columns: 2,
            children: [
              screenScenario('phone, light', build(), size: goldenPhone),
              screenScenario(
                'phone, dark',
                build(),
                size: goldenPhone,
                dark: true,
              ),
              screenScenario('web, light', build(), size: goldenWeb),
              screenScenario('web, dark', build(), size: goldenWeb, dark: true),
            ],
          ),
        ),
      );
    }
  });
}
