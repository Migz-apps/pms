import 'package:material_ui/material_ui.dart';

/// One colour in ten steps, from 50 (lightest) to 900 (darkest).
class ColorScale {
  const new(this.name, this.colors);

  static const steps = [50, 100, 200, 300, 400, 500, 600, 700, 800, 900];

  final String name;
  final List<Color> colors;

  Color operator [](int step) => colors[steps.indexOf(step)];
}

/// The approved "Indigo & Amber" brand palette.
///
/// Screens never use these directly: they read the theme (the colour scheme
/// and StatusColors), so a colour is changed in one place.
abstract final class BrandPalette {
  /// Trust: main buttons, links, active tabs. 600 is the brand colour.
  static const indigo = ColorScale('Indigo', [
    Color(0xFFEEF0FB),
    Color(0xFFDADEF6),
    Color(0xFFB6BDEC),
    Color(0xFF8C96DE),
    Color(0xFF6370CD),
    Color(0xFF4452B8),
    Color(0xFF33409C),
    Color(0xFF29337D),
    Color(0xFF1F2760),
    Color(0xFF161C45),
  ]);

  /// Warmth: highlights and secondary actions, always with dark text.
  static const amber = ColorScale('Amber', [
    Color(0xFFFFF7EB),
    Color(0xFFFEEBCB),
    Color(0xFFFDD593),
    Color(0xFFFBBB5A),
    Color(0xFFF5A02E),
    Color(0xFFE08A12),
    Color(0xFFB86E0B),
    Color(0xFF8F540C),
    Color(0xFF6B3F0E),
    Color(0xFF4A2C0C),
  ]);

  /// Warm neutrals: backgrounds, borders and text (600 and darker for text).
  static const sand = ColorScale('Sand', [
    Color(0xFFFAF8F5),
    Color(0xFFF2EFEA),
    Color(0xFFE4DFD7),
    Color(0xFFCFC8BD),
    Color(0xFFA9A093),
    Color(0xFF857C70),
    Color(0xFF675F55),
    Color(0xFF4D463E),
    Color(0xFF332E29),
    Color(0xFF1D1A17),
  ]);

  static const List<ColorScale> scales = [indigo, amber, sand];

  static const white = Color(0xFFFFFFFF);
  static const black = Color(0xFF000000);

  static const success = Color(0xFF1F8A5B);
  static const warning = Color(0xFFE08A12);
  static const error = Color(0xFFC2352B);
  static const info = Color(0xFF2F6FB0);
}
