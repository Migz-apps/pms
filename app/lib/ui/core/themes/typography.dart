import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Plus Jakarta Sans, bundled in the app (see pubspec.yaml).
const appFontFamily = 'PlusJakartaSans';

/// Digits of equal width, so amounts line up in columns and do not jump
/// while they change.
const tabularFigures = [FontFeature.tabularFigures()];

/// The brand's weights on top of Material's sizes: bold headings with slightly
/// tighter letters, medium labels, regular body text.
TextTheme appTextTheme(TextTheme base) {
  TextStyle? heading(TextStyle? style, FontWeight weight) =>
      style?.copyWith(fontWeight: weight, letterSpacing: -0.2);
  return base.copyWith(
    displayLarge: heading(base.displayLarge, FontWeight.w800),
    displayMedium: heading(base.displayMedium, FontWeight.w800),
    displaySmall: heading(base.displaySmall, FontWeight.w800),
    headlineLarge: heading(base.headlineLarge, FontWeight.w800),
    headlineMedium: heading(base.headlineMedium, FontWeight.w700),
    headlineSmall: heading(base.headlineSmall, FontWeight.w700),
    titleLarge: base.titleLarge?.copyWith(fontWeight: FontWeight.w700),
    titleMedium: base.titleMedium?.copyWith(fontWeight: FontWeight.w600),
    titleSmall: base.titleSmall?.copyWith(fontWeight: FontWeight.w600),
    labelLarge: base.labelLarge?.copyWith(fontWeight: FontWeight.w700),
    labelMedium: base.labelMedium?.copyWith(fontWeight: FontWeight.w600),
    labelSmall: base.labelSmall?.copyWith(fontWeight: FontWeight.w600),
  );
}

/// Adds the font's licence (SIL Open Font License) to the app's licences page.
void registerFontLicence() {
  LicenseRegistry.addLicense(() async* {
    final text = await rootBundle.loadString('assets/fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(const ['Plus Jakarta Sans'], text);
  });
}
