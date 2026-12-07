import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:pms/ui/core/themes/app_theme.dart';

/// Screenshot tests (alchemist) run in CI mode on every machine: text is drawn
/// as blocks and shadows are flattened, so the committed images are identical
/// on Windows and on the Linux CI machines. For readable screens, run the
/// catalogue (see README).
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  await AlchemistConfig.runWithConfig(
    config: AlchemistConfig(
      theme: appLightTheme,
      platformGoldensConfig: const PlatformGoldensConfig(enabled: false),
    ),
    run: testMain,
  );
}
