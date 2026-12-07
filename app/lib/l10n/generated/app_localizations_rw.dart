// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kinyarwanda (`rw`).
class AppLocalizationsRw extends AppLocalizations {
  AppLocalizationsRw([String locale = 'rw']) : super(locale);

  @override
  String get appTitle => 'PMS';

  @override
  String get systemStatusTitle => 'Uko sisitemu ihagaze';

  @override
  String get statusApi => 'API';

  @override
  String get statusDatabase => 'Ububiko bw\'amakuru';

  @override
  String get statusPostgis => 'PostGIS';

  @override
  String get statusOk => 'Birakora';

  @override
  String get statusUnavailable => 'Ntibiboneka';

  @override
  String get refresh => 'Vugurura';

  @override
  String get serverUnreachable => 'Ntibishoboka kugera kuri seriveri.';

  @override
  String get retry => 'Ongera ugerageze';

  @override
  String get settingsTitle => 'Igenamiterere';

  @override
  String get languageTitle => 'Ururimi';

  @override
  String get languageFirstLaunchIntro =>
      'Hitamo ururimi rwa porogaramu. Uzashobora kuruhindura nyuma mu Igenamiterere.';

  @override
  String get continueButton => 'Komeza';

  @override
  String get syncTitle => 'Guhuza amakuru';

  @override
  String syncLastSynced(String time) {
    return 'Byahujwe bwa nyuma $time';
  }

  @override
  String get syncNever => 'Ntibirahuzwa';

  @override
  String get syncNow => 'Huza ubu';

  @override
  String get syncFailed => 'Guhuza byanze. Porogaramu izongera igerageze.';

  @override
  String get dateDayLetters => 'DD';

  @override
  String get dateMonthLetters => 'MM';

  @override
  String get dateYearLetters => 'YYYY';

  @override
  String dateInvalid(String format) {
    return 'Andika itariki mu buryo $format.';
  }
}
