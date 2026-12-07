import 'package:alchemist/alchemist.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/l10n/app_localization_delegates.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/themes/app_theme.dart';

const goldenPhone = Size(390, 720);
const goldenTablet = Size(800, 640);
const goldenWeb = Size(1280, 720);

/// A screenshot scenario: [child] as an app screen of [size], in light or
/// dark mode.
GoldenTestScenario screenScenario(
  String name,
  Widget child, {
  required Size size,
  bool dark = false,
}) => GoldenTestScenario(
  name: name,
  child: SizedBox.fromSize(
    size: size,
    child: MediaQuery(
      data: MediaQueryData(size: size),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: dark ? appDarkTheme : appLightTheme,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      ),
    ),
  ),
);
