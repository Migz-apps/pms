import 'package:material_ui/material_ui.dart';
import 'package:pms/ui/core/themes/brand_palette.dart';

/// The kinds of status the app shows, each with its own colours.
enum StatusTone { success, warning, error, info, neutral }

/// The colours of one status: [strong] for fills such as progress bars,
/// [background] and [text] for badges and banners. Text and icons always use
/// [text], which is readable on [background].
@immutable
class ToneColors {
  const new({
    required this.strong,
    required this.background,
    required this.text,
  });

  final Color strong;
  final Color background;
  final Color text;

  ToneColors lerp(ToneColors other, double t) => ToneColors(
    strong: Color.lerp(strong, other.strong, t)!,
    background: Color.lerp(background, other.background, t)!,
    text: Color.lerp(text, other.text, t)!,
  );
}

/// Status colours for light and dark mode, read from the theme with
/// `context.statusColors`.
@immutable
class StatusColors extends ThemeExtension<StatusColors> {
  const new({
    required this.success,
    required this.warning,
    required this.error,
    required this.info,
    required this.neutral,
  });

  static const light = StatusColors(
    success: ToneColors(
      strong: BrandPalette.success,
      background: Color(0xFFE7F5EE),
      text: Color(0xFF146B45),
    ),
    warning: ToneColors(
      strong: BrandPalette.warning,
      background: Color(0xFFFFF4E0),
      text: Color(0xFF8F540C),
    ),
    error: ToneColors(
      strong: BrandPalette.error,
      background: Color(0xFFFCEBEA),
      text: Color(0xFFA12A21),
    ),
    info: ToneColors(
      strong: BrandPalette.info,
      background: Color(0xFFE8F1FA),
      text: Color(0xFF245A91),
    ),
    neutral: ToneColors(
      strong: Color(0xFF857C70),
      background: Color(0xFFF2EFEA),
      text: Color(0xFF675F55),
    ),
  );

  static const dark = StatusColors(
    success: ToneColors(
      strong: Color(0xFF7FDDB0),
      background: Color(0xFF173A2A),
      text: Color(0xFF7FDDB0),
    ),
    warning: ToneColors(
      strong: Color(0xFFFBBB5A),
      background: Color(0xFF3D2C10),
      text: Color(0xFFFBBB5A),
    ),
    error: ToneColors(
      strong: Color(0xFFF5A39C),
      background: Color(0xFF3F1A17),
      text: Color(0xFFF5A39C),
    ),
    info: ToneColors(
      strong: Color(0xFF9CC4EE),
      background: Color(0xFF172A3F),
      text: Color(0xFF9CC4EE),
    ),
    neutral: ToneColors(
      strong: Color(0xFFA9A093),
      background: Color(0xFF332E29),
      text: Color(0xFFCFC8BD),
    ),
  );

  final ToneColors success;
  final ToneColors warning;
  final ToneColors error;
  final ToneColors info;
  final ToneColors neutral;

  ToneColors operator [](StatusTone tone) => switch (tone) {
    StatusTone.success => success,
    StatusTone.warning => warning,
    StatusTone.error => error,
    StatusTone.info => info,
    StatusTone.neutral => neutral,
  };

  @override
  StatusColors copyWith({
    ToneColors? success,
    ToneColors? warning,
    ToneColors? error,
    ToneColors? info,
    ToneColors? neutral,
  }) => StatusColors(
    success: success ?? this.success,
    warning: warning ?? this.warning,
    error: error ?? this.error,
    info: info ?? this.info,
    neutral: neutral ?? this.neutral,
  );

  @override
  StatusColors lerp(StatusColors? other, double t) {
    if (other == null) return this;
    return StatusColors(
      success: success.lerp(other.success, t),
      warning: warning.lerp(other.warning, t),
      error: error.lerp(other.error, t),
      info: info.lerp(other.info, t),
      neutral: neutral.lerp(other.neutral, t),
    );
  }
}

extension StatusColorsOfContext on BuildContext {
  StatusColors get statusColors => Theme.of(this).extension<StatusColors>()!;
}
