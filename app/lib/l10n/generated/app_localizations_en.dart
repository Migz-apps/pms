// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'PMS';

  @override
  String get systemStatusTitle => 'System status';

  @override
  String get statusApi => 'API';

  @override
  String get statusDatabase => 'Database';

  @override
  String get statusPostgis => 'PostGIS';

  @override
  String get statusOk => 'OK';

  @override
  String get statusUnavailable => 'Unavailable';

  @override
  String get refresh => 'Refresh';

  @override
  String get serverUnreachable => 'Can\'t reach the server.';

  @override
  String get retry => 'Retry';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get languageTitle => 'Language';

  @override
  String get languageFirstLaunchIntro =>
      'Choose the language for the app. You can change it later in Settings.';

  @override
  String get continueButton => 'Continue';

  @override
  String get syncTitle => 'Sync';

  @override
  String syncLastSynced(String time) {
    return 'Last synced $time';
  }

  @override
  String get syncNever => 'Not synced yet';

  @override
  String get syncNow => 'Sync now';

  @override
  String get syncFailed => 'Couldn\'t sync. The app will try again.';

  @override
  String get dateDayLetters => 'DD';

  @override
  String get dateMonthLetters => 'MM';

  @override
  String get dateYearLetters => 'YYYY';

  @override
  String dateInvalid(String format) {
    return 'Enter a date as $format.';
  }
}
