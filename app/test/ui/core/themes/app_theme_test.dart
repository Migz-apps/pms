import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/ui/core/themes/app_theme.dart';
import 'package:pms/ui/core/themes/brand_palette.dart';
import 'package:pms/ui/core/themes/breakpoints.dart';
import 'package:pms/ui/core/themes/dimensions.dart';
import 'package:pms/ui/core/themes/status_colors.dart';
import 'package:pms/ui/core/themes/typography.dart';

void main() {
  test('light mode uses the brand indigo, dark mode a lighter one', () {
    expect(appLightTheme.colorScheme.primary, BrandPalette.indigo[600]);
    expect(appLightTheme.brightness, Brightness.light);
    expect(appDarkTheme.colorScheme.primary, BrandPalette.indigo[300]);
    expect(appDarkTheme.brightness, Brightness.dark);
  });

  test('both modes carry the status colours', () {
    expect(appLightTheme.extension<StatusColors>(), StatusColors.light);
    expect(appDarkTheme.extension<StatusColors>(), StatusColors.dark);
  });

  test('text uses the bundled font', () {
    for (final theme in [appLightTheme, appDarkTheme]) {
      expect(theme.textTheme.bodyMedium?.fontFamily, appFontFamily);
      expect(theme.textTheme.headlineSmall?.fontFamily, appFontFamily);
    }
  });

  test('buttons are at least the minimum touch height', () {
    final styles = [
      appLightTheme.filledButtonTheme.style,
      appLightTheme.outlinedButtonTheme.style,
      appLightTheme.textButtonTheme.style,
    ];
    for (final style in styles) {
      final size = style!.minimumSize!.resolve({})!;
      expect(size.height, minTouchTarget);
    }
  });

  test('screen widths map to Material size classes', () {
    expect(windowSizeFor(360), WindowSize.compact);
    expect(windowSizeFor(599), WindowSize.compact);
    expect(windowSizeFor(600), WindowSize.medium);
    expect(windowSizeFor(839), WindowSize.medium);
    expect(windowSizeFor(840), WindowSize.expanded);
    expect(windowSizeFor(1199), WindowSize.expanded);
    expect(windowSizeFor(1200), WindowSize.large);
    expect(WindowSize.medium.isWide, isFalse);
    expect(WindowSize.expanded.isWide, isTrue);
  });
}
