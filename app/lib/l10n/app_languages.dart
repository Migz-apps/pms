import 'package:material_ui/material_ui.dart';

/// A language the app is available in, named in that language so people
/// recognise their own.
class AppLanguage {
  const new(this.locale, this.nativeName);

  final Locale locale;
  final String nativeName;
}

const List<AppLanguage> appLanguages = [
  AppLanguage(Locale('en'), 'English'),
  AppLanguage(Locale('fr'), 'Français'),
  AppLanguage(Locale('rw'), 'Ikinyarwanda'),
];

/// The first of the phone's languages that the app offers, else English.
///
/// Most phones cannot be set to Kinyarwanda, so this only preselects the
/// first-launch choice; people pick their language in the app.
Locale preferredAppLocale(List<Locale> phoneLocales) {
  for (final phone in phoneLocales) {
    for (final language in appLanguages) {
      if (language.locale.languageCode == phone.languageCode) {
        return language.locale;
      }
    }
  }
  return appLanguages.first.locale;
}

/// The app language with this code, or null if the app does not offer it.
Locale? appLocaleFor(String? languageCode) {
  for (final language in appLanguages) {
    if (language.locale.languageCode == languageCode) return language.locale;
  }
  return null;
}
