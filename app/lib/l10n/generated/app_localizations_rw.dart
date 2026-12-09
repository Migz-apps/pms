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

  @override
  String get signInTitle => 'Injira';

  @override
  String get signInIntro =>
      'Andika nimero ya telefone yawe. Turakoherereza kode yo kwinjira cyangwa gufungura konti.';

  @override
  String get signInIntroEmail =>
      'Andika imeyili yawe. Turakoherereza kode yo kwinjira cyangwa gufungura konti.';

  @override
  String get phoneLabel => 'Nimero ya telefone';

  @override
  String get emailLabel => 'Imeyili';

  @override
  String get useEmailInstead => 'Koresha imeyili';

  @override
  String get usePhoneInstead => 'Koresha nimero ya telefone';

  @override
  String get sendCode => 'Ohereza kode';

  @override
  String get codeTitle => 'Andika kode';

  @override
  String codeSentTo(String destination) {
    return 'Twohereje kode y\'imibare 6 kuri $destination.';
  }

  @override
  String get codeLabel => 'Kode y\'imibare 6';

  @override
  String get resendCode => 'Ohereza kode nshya';

  @override
  String resendIn(String time) {
    return 'Kode nshya mu $time';
  }

  @override
  String get errorInvalidCode => 'Iyi kode si yo cyangwa yarengeje igihe.';

  @override
  String get errorTooManyCodes =>
      'Wagerageje inshuro nyinshi. Tegereza gato wongere ugerageze.';

  @override
  String get errorCountryNotSupported =>
      'Kode ntiziroherezwa muri iki gihugu kugeza ubu. Koresha imeyili yawe.';

  @override
  String get errorInvalidPhone =>
      'Andika nimero ya telefone igendanwa nyayo, urugero 0788 123 456.';

  @override
  String get errorInvalidEmail => 'Andika imeyili nyayo.';

  @override
  String get errorSomethingWrong => 'Habaye ikibazo. Ongera ugerageze.';

  @override
  String get accountSuspended => 'Iyi konti yahagaritswe. Vugana n\'ubufasha.';

  @override
  String get fieldRequired => 'Uzuza aha.';

  @override
  String get welcomeTitle => 'Murakaza neza';

  @override
  String get yourNameLabel => 'Izina ryawe';

  @override
  String get welcomeChoose => 'Uzakoresha porogaramu ute?';

  @override
  String get roleLandlordTitle => 'Mfite cyangwa ncunga inzu';

  @override
  String get roleLandlordText =>
      'Cunga inyubako, abapangayi n\'ubukode. Dusuzuma buri nyir\'inzu mbere yo kumufungurira.';

  @override
  String get roleTenantTitle => 'Ndakodesha';

  @override
  String get roleTenantText =>
      'Saba nyir\'inzu kukwemera, hanyuma ukurikirane ubukode bwawe n\'ibyo usaba.';

  @override
  String get landlordRequestTitle => 'Saba kuba nyir\'inzu';

  @override
  String get organisationNameLabel => 'Izina ry\'ikigo cyangwa inzu';

  @override
  String get unitCountLabel => 'Ibice bigera kuri bingahe?';

  @override
  String get unitCountInvalid => 'Andika umubare uhereye kuri 1.';

  @override
  String get areaLabel => 'Inzu zawe ziherereye he?';

  @override
  String get areaHint => 'urugero: Kicukiro, Kigali';

  @override
  String get sendRequest => 'Ohereza ubusabe';

  @override
  String get requestReviewTitle => 'Ubusabe bwawe burimo gusuzumwa';

  @override
  String get requestReviewText =>
      'Dusuzuma buri nyir\'inzu mbere yo kumufungurira. Uzagaruke nyuma cyangwa wongere urebe.';

  @override
  String get requestRejectedTitle => 'Ubusabe bwawe ntibwemewe';

  @override
  String requestRejectedReason(String reason) {
    return 'Impamvu: $reason';
  }

  @override
  String get requestAgain => 'Ohereza ubundi busabe';

  @override
  String get checkAgain => 'Ongera urebe';

  @override
  String get tenantRequestTitle => 'Huza na nyir\'inzu';

  @override
  String get tenantRequestIntro =>
      'Andika nimero cyangwa imeyili ya nyir\'inzu. Bimusabe niba utabifite.';

  @override
  String get landlordContactLabel => 'Telefone cyangwa imeyili ya nyir\'inzu';

  @override
  String get findLandlord => 'Shaka nyir\'inzu';

  @override
  String get landlordNotFound =>
      'Nta nyir\'inzu urakoresha iyi nimero cyangwa iyi meyili. Musabe kwiyandikisha.';

  @override
  String get chooseOrganisation => 'Ukodesha kuri nde?';

  @override
  String get tenantMessageLabel => 'Ukodesha ikihe gice? (si ngombwa)';

  @override
  String get tenantMessageHint => 'urugero: Inzu ya 3, igorofa rya kabiri';

  @override
  String get alreadyAsked => 'Wamaze gusaba uyu nyir\'inzu.';

  @override
  String get myRequestsTitle => 'Ubusabe bwawe';

  @override
  String tenantRequestWaiting(String name) {
    return 'Dutegereje igisubizo cya $name';
  }

  @override
  String tenantRequestDeclined(String name) {
    return '$name yanze ubusabe bwawe';
  }

  @override
  String get withdrawRequest => 'Kuraho';

  @override
  String get accountMenu => 'Konti';

  @override
  String get switchRoleTitle => 'Inshingano zawe';

  @override
  String get roleOwner => 'Nyir\'ikigo';

  @override
  String get roleManager => 'Umuyobozi';

  @override
  String get roleStaff => 'Umukozi';

  @override
  String get roleTenant => 'Umupangayi';

  @override
  String get profileTitle => 'Umwirondoro';

  @override
  String get save => 'Bika';

  @override
  String get change => 'Hindura';

  @override
  String get add => 'Ongeraho';

  @override
  String get notSet => 'Ntibyuzuye';

  @override
  String get devicesTitle => 'Ibikoresho byinjiye';

  @override
  String get thisDevice => 'Iki gikoresho';

  @override
  String lastActive(String date) {
    return 'Yaherukaga gukoreshwa $date';
  }

  @override
  String get signOut => 'Sohoka';

  @override
  String get signOutUnsentTitle => 'Hari impinduka zitaroherezwa';

  @override
  String signOutUnsentText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Impinduka $count ziracyari',
      one: 'Impinduka 1 iracyari',
    );
    return '$_temp0 kuri iyi telefone gusa. Tegereza ko zoherezwa, cyangwa usohoke ubu: zizaguma kuri iyi telefone, abandi batazibona, zoherezwe ubutaha winjiye hano. Kugeza icyo gihe ntizibitse mu buryo bwihishe.';
  }

  @override
  String get waitForSync => 'Tegereza';

  @override
  String get signOutAnyway => 'Sohoka uko byagenda kose';

  @override
  String get deleteAccount => 'Siba konti';

  @override
  String get deleteAccountText =>
      'Uzasohorwa ku bikoresho byose. Konti yawe izasibwa nyuma y\'iminsi 30; kongera kwinjira mbere y\'icyo gihe bihagarika isiba. Inyandiko z\'ubwishyu zigumaho, nta zina ryawe.';

  @override
  String get deleteAccountConfirm => 'Siba';

  @override
  String get transferOwnershipFirst =>
      'Banza uhe undi muntu uruhare rwa nyir\'ikigo.';

  @override
  String get contactInUse => 'Indi konti isanzwe iyikoresha.';

  @override
  String get tenantRequestsIncomingTitle => 'Abasaba kwinjira';

  @override
  String get noTenantRequests => 'Nta busabe butegereje';

  @override
  String get noTenantRequestsText =>
      'Iyo umuntu ukodesha iwawe asabye kwinjira, ubusabe bwe bugaragara hano.';

  @override
  String get accept => 'Emera';

  @override
  String get decline => 'Anga';

  @override
  String get alreadyMember => 'Usanzwe uri muri iki kigo.';

  @override
  String waitBeforeRetry(String time) {
    return 'Uzongera ugerageze mu $time.';
  }
}
