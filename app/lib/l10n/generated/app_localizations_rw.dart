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

  @override
  String get appearanceTitle => 'Imigaragarire';

  @override
  String get themeSystem => 'Bihuje na telefoni';

  @override
  String get themeLight => 'Urumuri';

  @override
  String get themeDark => 'Umwijima';

  @override
  String get rentPaid => 'Byishyuwe';

  @override
  String get rentPartial => 'Byishyuwe igice';

  @override
  String get rentLate => 'Byatinze';

  @override
  String get rentVacant => 'Ntawuyirimo';

  @override
  String get cancel => 'Kureka';

  @override
  String get datePick => 'Hitamo itariki';

  @override
  String get comingSoon => 'Biraza vuba';

  @override
  String get consoleTitle => 'Ubuyobozi bw\'urubuga';

  @override
  String get navHome => 'Ahabanza';

  @override
  String get navProperties => 'Imitungo';

  @override
  String get navTenants => 'Abapangayi';

  @override
  String get navMoney => 'Amafaranga';

  @override
  String get navMore => 'Ibindi';

  @override
  String get navPayments => 'Ubwishyu';

  @override
  String get navLease => 'Amasezerano y\'ubukode';

  @override
  String get navRequests => 'Ibisabwa';

  @override
  String get navTasks => 'Imirimo';

  @override
  String get navBuildings => 'Inyubako';

  @override
  String get navMaintenance => 'Gusana';

  @override
  String get navStaff => 'Abakozi';

  @override
  String get navReports => 'Raporo';

  @override
  String get navOverview => 'Incamake';

  @override
  String get navEarnings => 'Amafaranga yinjiye';

  @override
  String get navErrors => 'Amakosa';

  @override
  String get navPerformance => 'Imikorere';

  @override
  String get navUsers => 'Abakoresha n\'ibigo';

  @override
  String get navIdentityReviews => 'Igenzura ry\'umwirondoro';

  @override
  String get navAuditLog => 'Amateka y\'ibikorwa';

  @override
  String get navSupportSearch => 'Gushakisha ku bufasha';
}
