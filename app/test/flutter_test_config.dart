import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:pms/ui/core/themes/app_theme.dart';

/// The share of pixels a screenshot may differ by. Linux and Windows smooth
/// curved edges slightly differently (under 200 pixels per image), so the same
/// screenshots pass on both. Anything larger, such as a moved, resized or
/// recoloured component, still fails.
const double maxGoldenPixelDiff = 0.0001;

/// Screenshot tests (alchemist) run in CI mode on every machine: text is drawn
/// as blocks and shadows are flattened, so the committed images match on
/// Windows and on the Linux CI machines within [maxGoldenPixelDiff]. For
/// readable screens, run the catalogue (see README).
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  await AlchemistConfig.runWithConfig(
    config: AlchemistConfig(
      theme: appLightTheme,
      platformGoldensConfig: const PlatformGoldensConfig(enabled: false),
      ciGoldensConfig: const CiGoldensConfig(diffThreshold: maxGoldenPixelDiff),
    ),
    run: testMain,
  );
}
