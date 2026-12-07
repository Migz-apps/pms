// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'PMS';

  @override
  String get systemStatusTitle => 'État du système';

  @override
  String get statusApi => 'API';

  @override
  String get statusDatabase => 'Base de données';

  @override
  String get statusPostgis => 'PostGIS';

  @override
  String get statusOk => 'OK';

  @override
  String get statusUnavailable => 'Indisponible';

  @override
  String get refresh => 'Actualiser';

  @override
  String get serverUnreachable => 'Impossible de joindre le serveur.';

  @override
  String get retry => 'Réessayer';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get languageTitle => 'Langue';

  @override
  String get languageFirstLaunchIntro =>
      'Choisissez la langue de l\'application. Vous pourrez la changer plus tard dans les paramètres.';

  @override
  String get continueButton => 'Continuer';

  @override
  String get syncTitle => 'Synchronisation';

  @override
  String syncLastSynced(String time) {
    return 'Dernière synchronisation $time';
  }

  @override
  String get syncNever => 'Pas encore synchronisé';

  @override
  String get syncNow => 'Synchroniser';

  @override
  String get syncFailed =>
      'Échec de la synchronisation. L\'application réessaiera.';

  @override
  String get dateDayLetters => 'JJ';

  @override
  String get dateMonthLetters => 'MM';

  @override
  String get dateYearLetters => 'AAAA';

  @override
  String dateInvalid(String format) {
    return 'Saisissez une date au format $format.';
  }
}
