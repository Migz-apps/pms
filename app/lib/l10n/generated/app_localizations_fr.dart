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

  @override
  String get appearanceTitle => 'Apparence';

  @override
  String get themeSystem => 'Comme le téléphone';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get rentPaid => 'Payé';

  @override
  String get rentPartial => 'Payé en partie';

  @override
  String get rentLate => 'En retard';

  @override
  String get rentVacant => 'Libre';

  @override
  String get cancel => 'Annuler';

  @override
  String get datePick => 'Choisir une date';

  @override
  String get comingSoon => 'Bientôt disponible';

  @override
  String get consoleTitle => 'Console de la plateforme';

  @override
  String get navHome => 'Accueil';

  @override
  String get navProperties => 'Biens';

  @override
  String get navTenants => 'Locataires';

  @override
  String get navMoney => 'Argent';

  @override
  String get navMore => 'Plus';

  @override
  String get navPayments => 'Paiements';

  @override
  String get navLease => 'Bail';

  @override
  String get navRequests => 'Demandes';

  @override
  String get navTasks => 'Tâches';

  @override
  String get navBuildings => 'Bâtiments';

  @override
  String get navMaintenance => 'Entretien';

  @override
  String get navStaff => 'Personnel';

  @override
  String get navReports => 'Rapports';

  @override
  String get navOverview => 'Vue d\'ensemble';

  @override
  String get navEarnings => 'Revenus';

  @override
  String get navErrors => 'Erreurs';

  @override
  String get navPerformance => 'Performances';

  @override
  String get navUsers => 'Utilisateurs et organisations';

  @override
  String get navIdentityReviews => 'Vérifications d\'identité';

  @override
  String get navAuditLog => 'Journal d\'audit';

  @override
  String get navSupportSearch => 'Recherche support';
}
