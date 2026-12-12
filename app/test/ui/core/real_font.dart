import 'package:flutter/services.dart';
import 'package:pms/ui/core/themes/typography.dart';

const _weights = ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold'];

/// Loads the app's font for the test file that calls it. Tests otherwise draw
/// text as blocks of equal width, which hides how wide real words are.
Future<void> loadAppFont() async {
  final loader = FontLoader(appFontFamily);
  for (final weight in _weights) {
    loader.addFont(rootBundle.load('assets/fonts/PlusJakartaSans-$weight.ttf'));
  }
  await loader.load();
}
