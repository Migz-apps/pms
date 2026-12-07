import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/ui/core/themes/color_schemes.dart';
import 'package:pms/ui/core/themes/status_colors.dart';

// WCAG 2.1 level AA: 4.5:1 for text, 3:1 for borders, outlines and icons.
const _textMinimum = 4.5;
const _graphicsMinimum = 3.0;

double _contrast(Color a, Color b) {
  final first = a.computeLuminance();
  final second = b.computeLuminance();
  final lighter = first > second ? first : second;
  final darker = first > second ? second : first;
  return (lighter + 0.05) / (darker + 0.05);
}

void _expectAll(Map<String, (Color, Color)> pairs, double minimum) {
  for (final MapEntry(key: name, value: (front, back)) in pairs.entries) {
    expect(_contrast(front, back), greaterThanOrEqualTo(minimum), reason: name);
  }
}

void main() {
  final modes = {
    'light': (lightColorScheme, StatusColors.light),
    'dark': (darkColorScheme, StatusColors.dark),
  };

  for (final MapEntry(key: mode, value: (scheme, status)) in modes.entries) {
    group('$mode mode', () {
      test('text is readable on every background it is used on', () {
        _expectAll({
          'onSurface on surface': (scheme.onSurface, scheme.surface),
          'onSurface on cards': (scheme.onSurface, scheme.surfaceContainerLow),
          'muted text on surface': (scheme.onSurfaceVariant, scheme.surface),
          'muted text on cards': (
            scheme.onSurfaceVariant,
            scheme.surfaceContainerLow,
          ),
          'muted text on navigation bar': (
            scheme.onSurfaceVariant,
            scheme.surfaceContainerLowest,
          ),
          'links on surface': (scheme.primary, scheme.surface),
          'selected tab on navigation bar': (
            scheme.primary,
            scheme.surfaceContainerLowest,
          ),
          'onPrimary': (scheme.onPrimary, scheme.primary),
          'onSecondary': (scheme.onSecondary, scheme.secondary),
          'onTertiary': (scheme.onTertiary, scheme.tertiary),
          'onError': (scheme.onError, scheme.error),
          'onPrimaryContainer': (
            scheme.onPrimaryContainer,
            scheme.primaryContainer,
          ),
          'onSecondaryContainer': (
            scheme.onSecondaryContainer,
            scheme.secondaryContainer,
          ),
          'onErrorContainer': (scheme.onErrorContainer, scheme.errorContainer),
          'snackbars': (scheme.onInverseSurface, scheme.inverseSurface),
        }, _textMinimum);
      });

      test('status labels are readable on their badges', () {
        _expectAll({
          for (final tone in StatusTone.values)
            tone.name: (status[tone].text, status[tone].background),
        }, _textMinimum);
      });

      test('input borders and the vacant outline stand out', () {
        _expectAll({
          'input border on surface': (scheme.outline, scheme.surface),
          'input border on cards': (scheme.outline, scheme.surfaceContainerLow),
          'vacant outline on surface': (status.neutral.strong, scheme.surface),
          'vacant outline on cards': (
            status.neutral.strong,
            scheme.surfaceContainerLow,
          ),
        }, _graphicsMinimum);
      });
    });
  }
}
