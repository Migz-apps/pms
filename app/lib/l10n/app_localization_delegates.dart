import 'package:material_ui/material_ui.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/l10n/kinyarwanda_localizations.dart';

/// Every translation the app needs, for MaterialApp.localizationsDelegates.
///
/// Not AppLocalizations.localizationsDelegates: that list points at the
/// framework's Material texts, while this app uses package:material_ui.
final List<LocalizationsDelegate<dynamic>> appLocalizationsDelegates = [
  AppLocalizations.delegate,
  ...GlobalMaterialLocalizations.delegates,
  ...kinyarwandaFallbackDelegates,
];
