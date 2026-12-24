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
  String get serverUnreachable => 'Ntibishoboka kugera kuri seriveri.';

  @override
  String get retry => 'Ongera ugerageze';

  @override
  String get settingsTitle => 'Igenamiterere';

  @override
  String get settingsAccount => 'Konti';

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
  String get cancel => 'Bireke';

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
  String get navPayments => 'Ubwishyu';

  @override
  String get navLease => 'Amasezerano y\'ubukode';

  @override
  String get navTasks => 'Imirimo';

  @override
  String get navBuildings => 'Inyubako';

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

  @override
  String get addBuilding => 'Ongeraho inyubako';

  @override
  String get editBuilding => 'Hindura inyubako';

  @override
  String get buildingName => 'Izina ry\'inyubako';

  @override
  String get buildingNameHint => 'urugero: Kimironko Heights';

  @override
  String get buildingAddress => 'Aderesi cyangwa izina ry\'inyubako';

  @override
  String get buildingAddressHint =>
      'urugero: KG 7 Ave, cyangwa inyubako ya CHIC';

  @override
  String get buildingLandmark => 'Ikimenyetso kiyiranga (si ngombwa)';

  @override
  String get buildingLandmarkHint =>
      'urugero: Igipangu cy\'ubururu inyuma y\'isoko';

  @override
  String get locationNeeded =>
      'Andika aderesi cyangwa izina ry\'inyubako, cyangwa ushyire aho iri ku ikarita.';

  @override
  String get noBuildings => 'Nta nyubako uragira';

  @override
  String get noBuildingsText =>
      'Ongeraho inyubako yawe ya mbere, hanyuma amagorofa n\'ibice byayo.';

  @override
  String get noBuildingsStaffText =>
      'Inyubako zongeweho na nyir\'inzu cyangwa umucunga zigaragara hano.';

  @override
  String unitCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ibice $count',
      one: 'Igice 1',
      zero: 'Nta gice',
    );
    return '$_temp0';
  }

  @override
  String get showArchived => 'Erekana ibyabitswe';

  @override
  String get archived => 'Byabitswe';

  @override
  String get archive => 'Bika';

  @override
  String get restore => 'Garura';

  @override
  String get delete => 'Siba';

  @override
  String get edit => 'Hindura';

  @override
  String get moreActions => 'Ibindi';

  @override
  String get buildingGone => 'Iyi nyubako ntikiriho.';

  @override
  String get unitGone => 'Iki gice ntikikiriho.';

  @override
  String get archiveBuildingTitle => 'Bika iyi nyubako?';

  @override
  String get archiveUnitTitle => 'Bika iki gice?';

  @override
  String get archiveText =>
      'Ntikigaragara mu rutonde ariko amateka arabikwa. Ushobora kukigarura igihe cyose.';

  @override
  String get deleteBuildingTitle => 'Siba iyi nyubako?';

  @override
  String deleteBuildingText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Irasibwa kuri bose, hamwe n\'ibice byayo $count.',
      one: 'Irasibwa kuri bose, hamwe n\'igice cyayo.',
      zero: 'Irasibwa kuri bose.',
    );
    return '$_temp0 Ntibishobora gusubizwa inyuma.';
  }

  @override
  String get deleteUnitTitle => 'Siba iki gice?';

  @override
  String get deleteUnitText =>
      'Kirasibwa kuri bose. Ntibishobora gusubizwa inyuma.';

  @override
  String get locationTitle => 'Aho iherereye';

  @override
  String get setLocation => 'Shyira ku ikarita';

  @override
  String get noMapLocation => 'Ntiraba ku ikarita';

  @override
  String get openInGoogleMaps => 'Fungura muri Google Maps';

  @override
  String get openMapsFailed => 'Nta porogaramu ishoboye gufungura ikarita.';

  @override
  String get useMyLocation => 'Koresha aho ndi ubu';

  @override
  String get locationTurnedOff =>
      'Serivisi yo kumenya aho uri irafunze kuri iyi telefone.';

  @override
  String get locationDenied => 'Porogaramu ntiyemerewe kumenya aho uri.';

  @override
  String get locationUnavailable =>
      'Ntitwabashije kumenya aho uri. Gerageza uri hanze, cyangwa ushyiremo ibipimo by\'aho hantu.';

  @override
  String get openSettings => 'Fungura igenamiterere';

  @override
  String get coordinatesHelp =>
      'Muri Google Maps, kanda igihe kirekire aho hantu, hanyuma ukoporore imibare igaragara.';

  @override
  String get shortLinkNotSupported =>
      'Imiyoboro migufi ntiba irimo ibipimo. Koporora imibare ahubwo.';

  @override
  String get findPlace => 'Shaka';

  @override
  String get findPlaceLabel => 'Aderesi';

  @override
  String get findPlaceHint =>
      'urugero: KG 7 Ave, inyubako ya CHIC, cyangwa -1.944100, 30.061900';

  @override
  String get findNoResults =>
      'Nta cyabonetse. Gerageza irindi zina, cyangwa wimure ikarita.';

  @override
  String get moveMapHint =>
      'Imura ikarita kugira ngo akamenyetso kajye aho hantu.';

  @override
  String get removeLocation => 'Kura ku ikarita';

  @override
  String get done => 'Byarangiye';

  @override
  String get mapLabel => 'Ikarita y\'aho iherereye';

  @override
  String get floorsTitle => 'Amagorofa';

  @override
  String get addFloor => 'Ongeraho igorofa';

  @override
  String get editFloor => 'Hindura igorofa';

  @override
  String get floorName => 'Izina ry\'igorofa';

  @override
  String get floorNameHint => 'urugero: Hasi';

  @override
  String get floorLevel => 'Urwego';

  @override
  String get floorLevelHelp =>
      '0 ku igorofa yo hasi, 1 ku igorofa rya mbere, -1 munsi y\'ubutaka.';

  @override
  String get noFloors =>
      'Amagorofa si ngombwa. Yongereho niba ibice byawe biri ku nzego zitandukanye.';

  @override
  String get noFloor => 'Nta gorofa';

  @override
  String get floorLabel => 'Igorofa';

  @override
  String get unitsTitle => 'Ibice';

  @override
  String get addUnit => 'Ongeraho igice';

  @override
  String get editUnit => 'Hindura igice';

  @override
  String get unitName => 'Izina cyangwa nimero y\'igice';

  @override
  String get unitNameHint => 'urugero: A3 cyangwa Iduka 2';

  @override
  String get unitType => 'Ubwoko';

  @override
  String get noUnits =>
      'Nta bice uragira. Ongeraho amazu, ibyumba, amaduka cyangwa ahantu ukodesha.';

  @override
  String get unitTypeApartment => 'Inzu yo mu igorofa';

  @override
  String get unitTypeHouse => 'Inzu';

  @override
  String get unitTypeRoom => 'Icyumba';

  @override
  String get unitTypeOffice => 'Ibiro';

  @override
  String get unitTypeShop => 'Iduka';

  @override
  String get unitTypeMarketStall => 'Ikibanza mu isoko';

  @override
  String get unitTypeWarehouse => 'Ububiko';

  @override
  String get unitTypeParkingSpace => 'Aho guparika imodoka';

  @override
  String get categoryResidential => 'Ibyo guturamo';

  @override
  String get categoryCommercial => 'Iby\'ubucuruzi';

  @override
  String get categoryEither => 'Guturamo cyangwa ubucuruzi';

  @override
  String get sizeLabel => 'Ubuso (m²)';

  @override
  String get sizeRequired =>
      'Andika ubuso: ubu bwoko bw\'igice bukodeshwa hakurikijwe ubuso.';

  @override
  String get sizeInvalid => 'Andika ubuso, urugero: 45 cyangwa 45.5.';

  @override
  String get bedrooms => 'Ibyumba byo kuraramo';

  @override
  String get bathrooms => 'Ubwiherero';

  @override
  String get furnished => 'Harimo ibikoresho';

  @override
  String get privateBathroom => 'Ubwiherero bwihariye';

  @override
  String get streetFacing => 'Kireba ku muhanda';

  @override
  String get covered => 'Hafite igisenge';

  @override
  String get notesLabel => 'Ibisobanuro (si ngombwa)';

  @override
  String get yes => 'Yego';

  @override
  String get no => 'Oya';

  @override
  String get numberInvalid => 'Andika umubare wuzuye.';

  @override
  String get photosTitle => 'Amafoto';

  @override
  String get photosOptional =>
      'Si ngombwa: ongeraho amafoto niba ubishaka, urugero kugira ngo uzerekane aho hantu nyuma.';

  @override
  String get addPhoto => 'Ongeraho ifoto';

  @override
  String get takePhoto => 'Fata ifoto';

  @override
  String get choosePhoto => 'Hitamo mu mafoto';

  @override
  String get photoNeedsConnection =>
      'Kongeraho cyangwa gusiba amafoto bisaba interineti.';

  @override
  String get photoUploading => 'Ifoto iroherezwa…';

  @override
  String get deletePhotoTitle => 'Siba iyi foto?';

  @override
  String photoLabel(int number) {
    return 'Ifoto $number';
  }

  @override
  String get photoUnavailable => 'Ifoto ntiboneka nta interineti';

  @override
  String get floorLevelTaken =>
      'Iyi nyubako isanzwe ifite igorofa kuri uru rwego.';

  @override
  String get unitNameTaken =>
      'Iyi nyubako isanzwe ifite igice gifite iri zina.';

  @override
  String get cannotBeUndone => 'Ntibishobora gusubizwa inyuma.';

  @override
  String get unitCategory => 'Icyiciro';

  @override
  String get unitDetailsTitle => 'Ibisobanuro birambuye';

  @override
  String get deleteFloorTitle => 'Siba iyi gorofa?';

  @override
  String get deleteFloorText => 'Ibice byayo bigumye mu nyubako, nta gorofa.';

  @override
  String get needsAttention => 'Ibikeneye kwitabwaho';

  @override
  String reminderEndsIn(int days, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Amasezerano arangira mu minsi $days, ku ya $date',
      one: 'Amasezerano arangira ejo, ku ya $date',
    );
    return '$_temp0';
  }

  @override
  String get reminderEndsToday => 'Amasezerano arangira uyu munsi';

  @override
  String reminderEnded(int days, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'Itariki irangiriraho yarenze hashize iminsi $days ($date): soza cyangwa uhindure amasezerano.',
      one:
          'Itariki irangiriraho yarenze ejo ($date): soza cyangwa uhindure amasezerano.',
    );
    return '$_temp0';
  }

  @override
  String reminderNoticeIn(int days, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'Umunsi wa nyuma wo gutanga integuza ni mu minsi $days, ku ya $date',
      one: 'Umunsi wa nyuma wo gutanga integuza ni ejo, ku ya $date',
    );
    return '$_temp0';
  }

  @override
  String get reminderNoticeToday =>
      'Uyu munsi ni wo munsi wa nyuma wo gutanga integuza';

  @override
  String seeAll(int count) {
    return 'Reba byose ($count)';
  }

  @override
  String get noTenants => 'Nta bapangayi uragira';

  @override
  String get noTenantsText =>
      'Ongeraho abantu bakodesha iwawe. Ntibakeneye porogaramu; ushobora kuzayibatumiramo nyuma.';

  @override
  String get addTenant => 'Ongeraho umupangayi';

  @override
  String get editTenant => 'Hindura umupangayi';

  @override
  String get tenantName => 'Amazina yombi';

  @override
  String get tenantPhone => 'Telefone (si ngombwa)';

  @override
  String get tenantEmail => 'Imeyili (si ngombwa)';

  @override
  String get tenantContactHelp =>
      'Afite nimero ya telefone cyangwa imeyili, ashobora kuzajya muri porogaramu nyuma.';

  @override
  String get tenantContactInUse => 'Undi mupangayi asanzwe abifite.';

  @override
  String get noActiveLease => 'Nta masezerano ari gukora';

  @override
  String get usesTheApp => 'Akoresha porogaramu';

  @override
  String get notInTheApp => 'Ntarajya muri porogaramu';

  @override
  String get tenantGone => 'Uyu mupangayi ntakiriho.';

  @override
  String get contactTitle => 'Uko wamubona';

  @override
  String get leasesTitle => 'Amasezerano';

  @override
  String get noLeases => 'Nta masezerano arajyaho.';

  @override
  String leaseActiveSince(String date) {
    return 'Guhera ku ya $date';
  }

  @override
  String leaseEndedOn(String start, String end) {
    return 'Kuva ku ya $start kugeza ku ya $end';
  }

  @override
  String get archiveTenantTitle => 'Bika uyu mupangayi?';

  @override
  String get deleteTenantTitle => 'Siba uyu mupangayi?';

  @override
  String get deleteTenantText =>
      'Arasibwa kuri bose. Ntibishobora gusubizwa inyuma.';

  @override
  String get inviteToApp => 'Mutumire muri porogaramu';

  @override
  String inviteTitle(String name) {
    return 'Tumira $name muri porogaramu';
  }

  @override
  String inviteValidUntil(String date) {
    return 'Ikora rimwe, kugeza ku ya $date.';
  }

  @override
  String inviteHowTo(String choice) {
    return 'Muhe iyi kode. Muri porogaramu, ahitamo “$choice” akayandika. Kode nshya isimbura iyi.';
  }

  @override
  String get copyCode => 'Kopa kode';

  @override
  String get codeCopied => 'Kode yakopowe';

  @override
  String get sameContact => 'Telefone cyangwa imeyili ni bimwe';

  @override
  String linkRequestTitle(String name) {
    return '$name ni nde?';
  }

  @override
  String get linkRequestText =>
      'Niba wari waramwongeyeho nk\'umupangayi, hitamo umwirondoro we kugira ngo amasezerano ye agaragare muri porogaramu ye.';

  @override
  String get newTenantRecord => 'Umupangayi mushya';

  @override
  String get unitTenancyTitle => 'Umupangayi';

  @override
  String get addLease => 'Ongeraho amasezerano';

  @override
  String get editLease => 'Hindura amasezerano';

  @override
  String get leaseTitle => 'Amasezerano y\'ubukode';

  @override
  String get leaseGone => 'Aya masezerano ntakiriho.';

  @override
  String get leaseUnit => 'Igice';

  @override
  String get leaseTenant => 'Umupangayi';

  @override
  String get leaseStart => 'Itariki itangiriraho';

  @override
  String get leaseEnd => 'Itariki irangiriraho';

  @override
  String get leaseEndOptional => 'Itariki irangiriraho (si ngombwa)';

  @override
  String get leaseNoEnd => 'Nta tariki irangiriraho';

  @override
  String get leaseRent => 'Amafaranga y\'ubukode';

  @override
  String get leasePeriod => 'Ubukode bwishyurwa';

  @override
  String get rentPeriodMonthly => 'Buri kwezi';

  @override
  String get rentPeriodQuarterly => 'Buri mezi 3';

  @override
  String get rentPeriodHalfYearly => 'Buri mezi 6';

  @override
  String get rentPeriodYearly => 'Buri mwaka';

  @override
  String get leaseDueDay => 'Umunsi wo kwishyura';

  @override
  String dueDayValue(int day) {
    return 'Ku ya $day';
  }

  @override
  String get dueDayHelp =>
      'Kugeza ku ya 28, kugira ngo uwo munsi ubeho buri kwezi.';

  @override
  String get leaseDeposit => 'Ingwate';

  @override
  String get leaseDepositOptional => 'Ingwate (si ngombwa)';

  @override
  String get leaseNoDeposit => 'Nta yo';

  @override
  String get leaseNotice => 'Integuza';

  @override
  String get leaseNoticeOptional => 'Integuza mu minsi (si ngombwa)';

  @override
  String get noticeHelp =>
      'Igihe umwe mu mpande zombi agomba kubimenyesha mbere yo kugenda. Ibyibutsa birabikoresha.';

  @override
  String noticeDaysValue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Iminsi $days',
      one: 'Umunsi 1',
    );
    return '$_temp0';
  }

  @override
  String get amountInvalid => 'Andika amafaranga aruta zeru, urugero: 150000.';

  @override
  String get leaseStartNeeded => 'Andika itariki itangiriraho.';

  @override
  String get leaseEndAfterStart =>
      'Itariki irangiriraho igomba kuza nyuma y\'itariki itangiriraho.';

  @override
  String get noFreeUnits =>
      'Nta gice kidakodeshwa. Banza wongereho igice cyangwa usoze amasezerano.';

  @override
  String get noTenantsToChoose =>
      'Nta mupangayi uragira. Banza wongereho umwe.';

  @override
  String get changeAsksConfirmation =>
      'Umupangayi yemeje aya masezerano. Guhindura itariki cyangwa amafaranga bizamusaba kongera kuyemeza.';

  @override
  String get readFromDocument => 'Soma mu nyandiko';

  @override
  String get readingLease => 'Irasoma inyandiko…';

  @override
  String get readFromDocumentHelp =>
      'Telefone isoma PDF cyangwa amafoto y\'amasezerano, nta interineti, ikakwereka ibyo ibonye.';

  @override
  String get choosePdf => 'Hitamo PDF';

  @override
  String get choosePhotos => 'Hitamo amafoto mu yo ufite';

  @override
  String get foundInLeaseTitle => 'Ibyabonetse mu masezerano';

  @override
  String get foundInLeaseText =>
      'Genzura buri kintu mu masezerano. Kuramo akamenyetso ku bitari byo; uzashobora guhindura byose nyuma.';

  @override
  String get useTheseValues => 'Koresha ibi';

  @override
  String get nothingFoundInLease =>
      'Nta bikubiye mu masezerano byabonetse muri iyi nyandiko. Byuzuze wowe ubwawe.';

  @override
  String get leaseReadFailed =>
      'Inyandiko ntiyashoboye gusomwa. Uzuza ibikubiye mu masezerano wowe ubwawe.';

  @override
  String get leaseActive => 'Arakora';

  @override
  String leaseEndedBadge(String date) {
    return 'Yarangiye ku ya $date';
  }

  @override
  String get confirmedByTenant => 'Byemejwe n\'umupangayi';

  @override
  String get notConfirmedYet => 'Umupangayi ntarayemeza';

  @override
  String get leaseTermsTitle => 'Ibikubiye mu masezerano';

  @override
  String get endLease => 'Soza amasezerano';

  @override
  String get endLeaseOn => 'Umunsi wa nyuma w\'amasezerano';

  @override
  String get endLeaseTitle => 'Soza aya masezerano?';

  @override
  String endLeaseText(String date) {
    return 'Amasezerano arangira ku ya $date. Agumya mu mateka y\'umupangayi, kandi igice kikaba kidakodeshwa.';
  }

  @override
  String get deleteLeaseTitle => 'Siba aya masezerano?';

  @override
  String get leaseHasEnded => 'Aya masezerano yarangiye.';

  @override
  String get depositTitle => 'Ingwate';

  @override
  String get depositHeld => 'Ayo ufite ubu';

  @override
  String depositHeldNow(String amount) {
    return 'Ayo ufite ubu: $amount';
  }

  @override
  String get recordDeposit => 'Andika ingwate';

  @override
  String get depositKind => 'Icyabaye';

  @override
  String get depositReceived => 'Yakiriwe';

  @override
  String get depositDeduction => 'Yakaswe';

  @override
  String get depositRefund => 'Yasubijwe';

  @override
  String get depositAmount => 'Amafaranga';

  @override
  String get depositDate => 'Itariki';

  @override
  String get depositReason => 'Impamvu yakaswe';

  @override
  String get depositReasonOptional => 'Impamvu (si ngombwa)';

  @override
  String get depositReasonNeeded => 'Vuga impamvu aya mafaranga akaswe.';

  @override
  String get depositReversal => 'Iseswa';

  @override
  String get depositReverse => 'Sesa';

  @override
  String get depositReverseTitle => 'Usesa iki cyanditswe?';

  @override
  String depositReverseText(String amount) {
    return 'Ibi byandika iseswa rya $amount, ry\'uyu munsi. Icyanditswe kigumaho, kigaragazwa ko cyaseswe. Nyuma y\'iminsi 7, itsinda rya porogaramu ni ryo ryonyine rishobora gusesa icyanditswe.';
  }

  @override
  String get depositReverseReason => 'Impamvu giseswa';

  @override
  String get depositReverseReasonNeeded =>
      'Vuga impamvu iki cyanditswe giseswa.';

  @override
  String get depositReversed => 'Cyaseswe';

  @override
  String depositReversedOn(String date, String reason) {
    return 'Cyaseswe ku wa $date: $reason';
  }

  @override
  String get depositReverseAskPlatform =>
      'Kugisesa ubu, saba itsinda rya porogaramu.';

  @override
  String get moreThanHeld => 'Aya arenze ingwate ufite.';

  @override
  String get documentsTitle => 'Inyandiko';

  @override
  String get noDocument => 'Nta nyandiko yometseho';

  @override
  String get addDocument => 'Ongeraho inyandiko';

  @override
  String get documentPdf => 'Amasezerano (PDF)';

  @override
  String documentPhoto(int number) {
    return 'Ifoto ya $number';
  }

  @override
  String documentPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Amapaji $count',
      one: 'Ipaji 1',
    );
    return '$_temp0';
  }

  @override
  String get documentNeedsConnection =>
      'Kongeraho cyangwa gusiba inyandiko bisaba interineti.';

  @override
  String get deleteDocumentTitle => 'Siba iyi nyandiko?';

  @override
  String get documentInvalid =>
      'Iyi dosiye ntishobora kongerwamo. Ohereza PDF isanzwe, cyangwa ifoto ya JPEG, PNG cyangwa WebP.';

  @override
  String get documentTooLarge =>
      'Iyi PDF ni nini cyane: ntigomba kurenza MB 15 n\'amapaji 30.';

  @override
  String get pdfEncrypted => 'Ohereza PDF idafite ijambobanga.';

  @override
  String get tooManyDocuments =>
      'Amasezerano ashobora kugira inyandiko 20 gusa.';

  @override
  String get notSyncedYet =>
      'Ibi ntibiragera kuri seriveri. Tegereza ko telefone yohereza amakuru, hanyuma wongere ugerageze.';

  @override
  String get tenantAlreadyLinked =>
      'Uyu mupangayi asanzwe akoresha porogaramu.';

  @override
  String get alreadyTenant =>
      'Uyu muntu asanzwe ari umupangayi w\'uyu nyir\'inzu.';

  @override
  String get tenantContactTaken =>
      'Umwe mu bapangayi bawe asanzwe afite iyi telefone cyangwa imeyili. Hitamo uwo.';

  @override
  String get invitationCodeChoice => 'Mfite kode y\'ubutumire';

  @override
  String get invitationCodeChoiceText =>
      'Nyir\'inzu yaguhaye kode: muhuze ako kanya.';

  @override
  String get invitationCodeTitle => 'Injira ukoresheje kode';

  @override
  String get invitationCodeIntro =>
      'Andika kode nyir\'inzu yaguhaye. Ikora rimwe, mu minsi 7.';

  @override
  String get invitationCodeLabel => 'Kode y\'ubutumire';

  @override
  String get invitationCodeLength => 'Kode igizwe n\'inyuguti n\'imibare 8.';

  @override
  String get joinLandlord => 'Injira';

  @override
  String get invitationInvalid =>
      'Iyi kode ntikora. Yigenzure, cyangwa usabe nyir\'inzu indi nshya.';

  @override
  String get invitationTooManyTries =>
      'Kode zitari zo zabaye nyinshi. Ongera ugerageze nyuma y\'isaha imwe.';

  @override
  String get noLeaseYet => 'Nta masezerano arajyaho';

  @override
  String get noLeaseYetText =>
      'Nyir\'inzu namara kongeramo amasezerano yawe, uzayasoma unayemeze hano.';

  @override
  String get youConfirmed => 'Wemeje aya masezerano';

  @override
  String get pleaseConfirm => 'Soma kandi wemeze';

  @override
  String get confirmLease => 'Emeza amasezerano';

  @override
  String get confirmLeaseTitle => 'Wemeza aya masezerano?';

  @override
  String confirmLeaseText(String landlord) {
    return 'Wemeza ko ibikubiye muri aya masezerano n\'inyandiko ari byo mwumvikanyeho na $landlord.';
  }

  @override
  String get placeTitle => 'Aho ukodesha';

  @override
  String get landlord => 'Nyir\'inzu';

  @override
  String get landmark => 'Ikimenyetso kiyiranga';

  @override
  String get chargeRent => 'Ubukode';

  @override
  String get chargeServiceCharge => 'Amafaranga ya serivisi';

  @override
  String get chargeUtilities => 'Amazi n\'amashanyarazi';

  @override
  String get chargeLateFee => 'Amande y\'ubukererwe';

  @override
  String get chargeOther => 'Ibindi';

  @override
  String get chargeOpeningBalance => 'Ibyari bisanzwe bibereyemo';

  @override
  String get chargeCredit => 'Iminsi isubijwe';

  @override
  String get paymentCash => 'Amafaranga mu ntoki';

  @override
  String get paymentBank => 'Banki';

  @override
  String get paymentMobileMoney => 'Mobile money';

  @override
  String get reversedBadge => 'Byaseswe';

  @override
  String get unpaidBadge => 'Ntibirishyurwa';

  @override
  String get reverseInvoiceTitle => 'Gusesa iki giciro?';

  @override
  String get reversePaymentTitle => 'Gusesa ubu bwishyu?';

  @override
  String billingReverseText(String amount) {
    return 'Ibi byandika iseswa rya $amount, ry\'uyu munsi. Icyanditswe kigumaho, kigaragazwa ko cyaseswe. Nyuma y\'iminsi 7, itsinda rya porogaramu ni ryo ryonyine rishobora kugisesa.';
  }

  @override
  String get billingReverseReasonNeeded => 'Vuga impamvu ibi biseswa.';

  @override
  String get recordPayment => 'Andika ubwishyu';

  @override
  String get paymentAmount => 'Amafaranga yishyuwe';

  @override
  String stillOwedNow(String amount) {
    return 'Asigaye yishyurwa ubu: $amount';
  }

  @override
  String get paidOn => 'Yishyuwe ku itariki';

  @override
  String get paidOnFuture => 'Iyi tariki ntiragera.';

  @override
  String get paidBy => 'Uburyo bwo kwishyura';

  @override
  String get paymentMethodNeeded => 'Hitamo uko byishyuwe.';

  @override
  String get paymentReferenceOptional => 'Indango (si ngombwa)';

  @override
  String get paymentReferenceHelp =>
      'Urugero: nimero y\'igikorwa cya mobile money cyangwa indango ya banki.';

  @override
  String get noteOptional => 'Icyitonderwa (si ngombwa)';

  @override
  String get leaseEndedShort => 'ryarangiye';

  @override
  String get addCharge => 'Ongeraho igiciro';

  @override
  String get chargeKind => 'Icyo kigenewe';

  @override
  String get openingBalanceHelp =>
      'Ibyo umupangayi yari asanzwe abereyemo mbere y\'uko utangira gukoresha porogaramu. Ntibibarwa nk\'inyungu y\'uyu mwaka.';

  @override
  String get chargeAmount => 'Amafaranga';

  @override
  String get chargeDueDate => 'Igihe cyo kwishyura';

  @override
  String get chargeNote => 'Icyo ari cyo';

  @override
  String get chargeNoteNeeded => 'Vuga icyo iki giciro kigenewe.';

  @override
  String get paymentTitle => 'Ubwishyu';

  @override
  String get paymentGone => 'Ubu bwishyu ntibukiri hano';

  @override
  String get receiptAfterSync => 'Inyemezabwishyu nyuma yo guhuza';

  @override
  String get receiptTitle => 'Inyemezabwishyu';

  @override
  String get receiptNumber => 'Nimero';

  @override
  String get numberAfterSync => 'Nimero nyuma yo guhuza';

  @override
  String get receivedFrom => 'Yishyuwe na';

  @override
  String get paymentReference => 'Indango';

  @override
  String get note => 'Icyitonderwa';

  @override
  String get openReceipt => 'Fungura inyemezabwishyu';

  @override
  String get shareReceipt => 'Sangiza';

  @override
  String get creditAfterPayment => 'Amafaranga yarenzeho nyuma y\'iri yishyura';

  @override
  String get owedAfterPayment => 'Asigaye yishyurwa nyuma y\'iri yishyura';

  @override
  String get billingNotStarted =>
      'Ubukode butangira kwishyuzwa iyo aya masezerano ageze kuri seriveri.';

  @override
  String billingStartsOn(String date) {
    return 'Ubukode bwishyuzwa guhera ku wa $date, mbere ya buri gihe cyo kwishyura.';
  }

  @override
  String get chargesTitle => 'Ibiciro';

  @override
  String get paymentsTitle => 'Ubwishyu';

  @override
  String get showAll => 'Erekana byose';

  @override
  String lateSince(String date) {
    return 'Byatinze kuva ku wa $date';
  }

  @override
  String get tenantCredit => 'Byishyuwe mbere';

  @override
  String get stillOwed => 'Asigaye yishyurwa';

  @override
  String dueOn(String date) {
    return 'Kwishyura ku wa $date';
  }

  @override
  String paidOnDay(String date) {
    return 'Yishyuwe ku wa $date';
  }

  @override
  String get lateFee => 'Amande y\'ubukererwe';

  @override
  String get lateFeeHelp =>
      'Niba amasezerano yawe ayiteganya gusa. Yongerwa rimwe kuri buri giciro kitarishyurwa nyuma y\'iminsi y\'imbabazi.';

  @override
  String get lateFeeNone => 'Nta yo';

  @override
  String get lateFeeFixed => 'Amafaranga adahinduka';

  @override
  String get lateFeePercent => 'Ijanisha ry\'ibitarishyurwa';

  @override
  String get lateFeeAmount => 'Amafaranga y\'amande';

  @override
  String get lateFeePercentOfUnpaid => 'Ijanisha ry\'ibitarishyurwa';

  @override
  String get lateFeePercentInvalid =>
      'Andika ijanisha riruta 0, ritarenze 100.';

  @override
  String get lateFeeGraceDays => 'Iminsi y\'imbabazi';

  @override
  String get lateFeeGraceHelp =>
      'Iminsi nyuma y\'igihe cyo kwishyura mbere y\'uko amande yongerwaho.';

  @override
  String percentOfUnpaid(String percent) {
    return '$percent% by\'ibitarishyurwa';
  }

  @override
  String lateFeeValue(String fee, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'iminsi $days',
      one: 'umunsi 1',
    );
    return '$fee nyuma y\'$_temp0';
  }

  @override
  String get billingTitle => 'Ubukode n\'ubwishyu';

  @override
  String get moneySummary => 'Byose hamwe';

  @override
  String get arrearsTitle => 'Abatinze kwishyura';

  @override
  String arrearsDetail(String amount, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'iminsi $days',
      one: 'umunsi 1',
    );
    return '$amount byatinze $_temp0';
  }

  @override
  String get recentPayments => 'Ubwishyu bwa vuba';

  @override
  String get noPaymentsYet => 'Nta bwishyu buraboneka';

  @override
  String get noPaymentsYetText =>
      'Ubwishyu wanditse, mu ntoki, binyuze kuri banki cyangwa kuri mobile money, bugaragara hano hamwe n\'inyemezabwishyu zabwo.';

  @override
  String get lateInAll => 'Byatinze';

  @override
  String get owedInAll => 'Asigaye yishyurwa';

  @override
  String get billingShow => 'Erekana';

  @override
  String billingUnpaid(int count) {
    return 'Ntibirishyurwa ($count)';
  }

  @override
  String billingPaid(int count) {
    return 'Byishyuwe ($count)';
  }

  @override
  String get billingNothingUnpaid => 'Nta kindi gisigaye cyo kwishyura.';

  @override
  String get tenantNothingBilled =>
      'Nyir\'inzu ntarakwishyuza ikintu na kimwe.';

  @override
  String leaseFrom(String date) {
    return 'Guhera ku wa $date';
  }

  @override
  String nextCharge(String date) {
    return 'Igikurikira, kwishyura ku wa $date';
  }

  @override
  String get seePayments => 'Reba ubwishyu';

  @override
  String get seeLease => 'Reba amasezerano';

  @override
  String get importTenants => 'Injiza abapangayi';

  @override
  String importIntro(int max) {
    return 'Injiza abapangayi usanzwe ufite, hamwe n\'ibice bakodesha, amasezerano yabo, ingwate n\'ibyo bakirimo. Nta kibikwa mbere y\'uko usuzuma imirongo ukayinjiza. Imirongo itarenze $max icyarimwe.';
  }

  @override
  String get importFromFile => 'Imbonerahamwe (CSV cyangwa Excel)';

  @override
  String get importFromFileText =>
      'Banza ubike dosiye ishaje ya .xls nka .xlsx cyangwa CSV.';

  @override
  String get importFromCamera => 'Fotora igitabo cy\'abapangayi';

  @override
  String get importFromGallery => 'Hitamo amafoto y\'igitabo cy\'abapangayi';

  @override
  String get importPhotosText =>
      'Ibitabo byanditswe n\'imashini ni byo bisomeka neza. Inyandiko y\'intoki akenshi ntisomeka neza: icyo gihe wandika ibyo telefone itashoboye gusoma.';

  @override
  String get importReading => 'Gusoma inyandiko…';

  @override
  String get importNeedsConnection => 'Kwinjiza bisaba interineti.';

  @override
  String get importFileNotSupported =>
      'Iyi dosiye ntisomeka. Yibike nka .xlsx cyangwa CSV wongere ugerageze.';

  @override
  String get importFileTooLarge =>
      'Iyi dosiye ni nini cyane: ntigomba kurenza MB 5.';

  @override
  String get importNothingFound => 'Nta murongo wabonetse muri iyi nyandiko.';

  @override
  String importTooManyRows(int count, int max) {
    return 'Iyi nyandiko ifite imirongo $count. Injiza itarenze $max icyarimwe: yigabanyemo ibice, urugero dosiye imwe kuri buri nyubako.';
  }

  @override
  String get importColumnsTitle => 'Huza inkingi';

  @override
  String get importColumnsHelp =>
      'Vuga ibiri muri buri nkingi. Inkingi ukuyemo ntizinjizwa.';

  @override
  String get importFirstRowHeadings =>
      'Umurongo wa mbere urimo imitwe y\'inkingi';

  @override
  String importColumn(int number) {
    return 'Inkingi ya $number';
  }

  @override
  String importColumnSample(String values) {
    return 'Urugero: $values';
  }

  @override
  String get importColumnHolds => 'Irimo';

  @override
  String get importColumnLeaveOut => 'Yikuremo';

  @override
  String get importColumnsNeeded =>
      'Hitamo inkingi zirimo izina ry\'umupangayi n\'igice.';

  @override
  String get importFieldBuildingAddress => 'Aderesi y\'inyubako';

  @override
  String get importFieldBalanceOwed =>
      'Ibyo yari abereyemo mbere (umwenda wo gutangiriraho)';

  @override
  String get importFieldBalanceDueDate => 'Umwenda guhera ku wa';

  @override
  String get importFieldDepositPaid => 'Ingwate yatanzwe';

  @override
  String get importFieldRentPeriod => 'Igihe cyo kwishyura ubukode';

  @override
  String get importFieldNotes => 'Icyitonderwa';

  @override
  String get importReviewTitle => 'Suzuma ibyinjizwa';

  @override
  String get importReviewHelp =>
      'Nta kibikwa mbere yo kwinjiza. Fungura umurongo kugira ngo uwukosore cyangwa uwukuremo.';

  @override
  String get importDefaultsTitle => 'Ku mirongo itabivuga';

  @override
  String get importDefaultBuilding => 'Inyubako';

  @override
  String get importBuildingFromDocument => 'Nk\'uko biri mu nyandiko';

  @override
  String get importNoDefault => 'Ntibyashyizweho';

  @override
  String get importCheck => 'Suzuma imirongo';

  @override
  String importChecking(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'imirongo $count',
      one: 'umurongo 1',
    );
    return 'Gusuzuma $_temp0…';
  }

  @override
  String importSave(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'imirongo $count',
      one: 'umurongo 1',
    );
    return 'Injiza $_temp0';
  }

  @override
  String get importSaving => 'Kwinjiza…';

  @override
  String importAllReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Imirongo yose uko ari $count yiteguye.',
      one: 'Umurongo witeguye.',
    );
    return '$_temp0';
  }

  @override
  String get importNoRowIncluded => 'Imirongo yose yakuwemo.';

  @override
  String get importNoLongerValid =>
      'Imirongo imwe ntikiri yo. Ongera usuzume imirongo.';

  @override
  String get importConfirmUnsure =>
      'Fungura imirongo yanditseho \"byo kugenzura\", wemeze agaciro kayo, maze wongere usuzume imirongo.';

  @override
  String get importRowReady => 'Witeguye';

  @override
  String importRowToFix(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count byo gukosora',
      one: '1 cyo gukosora',
    );
    return '$_temp0';
  }

  @override
  String importRowToCheck(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count byo kugenzura',
      one: '1 cyo kugenzura',
    );
    return '$_temp0';
  }

  @override
  String get importRowNotChecked => 'Ntirasuzumwa';

  @override
  String get importRowLeftOut => 'Wakuwemo';

  @override
  String importRowTitle(int number) {
    return 'Umurongo wa $number';
  }

  @override
  String get importUnsureNote =>
      'Telefone ntiyari izi neza iki gaciro: kigenzure.';

  @override
  String get importUnreadableNote => 'Iki gaciro ntigisomeka. Gikosore.';

  @override
  String get importCreditNote =>
      'Yishyuye mbere: siga ahangaha ari ubusa, maze wandike ubwishyu nyuma yo kwinjiza.';

  @override
  String get importLeaveOut => 'Kuramo uyu murongo';

  @override
  String importSameTenantAs(int row) {
    return 'Umupangayi umwe n\'uwo ku murongo wa $row';
  }

  @override
  String importTenantExists(String name) {
    return '$name asanzwe afite iyi nimero ya telefone cyangwa iyi imeyili.';
  }

  @override
  String importLinkTenant(String name) {
    return 'Huza na $name';
  }

  @override
  String importLinkedTo(String name) {
    return 'Byahujwe na $name';
  }

  @override
  String get importUnlinkTenant => 'Kuraho ihuzwa';

  @override
  String get importSeePhoto => 'Reba ifoto';

  @override
  String get importDoneTitle => 'Kwinjiza byarangiye';

  @override
  String importDoneText(int tenants, int leases, int units, int buildings) {
    String _temp0 = intl.Intl.pluralLogic(
      tenants,
      locale: localeName,
      other: 'abapangayi $tenants',
      one: 'umupangayi 1',
    );
    String _temp1 = intl.Intl.pluralLogic(
      leases,
      locale: localeName,
      other: 'amasezerano $leases',
      one: 'amasezerano 1',
    );
    String _temp2 = intl.Intl.pluralLogic(
      units,
      locale: localeName,
      other: 'ibice bishya $units',
      one: 'igice gishya 1',
    );
    String _temp3 = intl.Intl.pluralLogic(
      buildings,
      locale: localeName,
      other: 'inyubako nshya $buildings',
      one: 'inyubako nshya 1',
    );
    return 'Hinjijwe: $_temp0, $_temp1, $_temp2 na $_temp3. Bigaragara kuri iyi telefone nyuma yo guhuza amakuru gukurikiraho.';
  }

  @override
  String get navInbox => 'Ubutumwa';

  @override
  String get inboxTitle => 'Ubutumwa';

  @override
  String get inboxEmpty => 'Nta butumwa buraza';

  @override
  String get inboxEmptyText =>
      'Kwibutsa, ubwishyu n\'ubutumwa bizagaragara hano.';

  @override
  String get inboxMarkAllRead => 'Byose byasomwe';

  @override
  String get inboxUnread => 'Bitarasomwa';

  @override
  String get pushCardTitle => 'Bona kwibutswa ubukode n\'inyemezabwishyu';

  @override
  String get pushCardText =>
      'Emera ubutumwa kugira ngo umenye iby\'ubwishyu, ubukode bugomba kwishyurwa n\'ubutumwa, n\'iyo porogaramu ifunze.';

  @override
  String get pushAllow => 'Emera';

  @override
  String get pushNotNow => 'Ubundi';

  @override
  String get pushOffTitle => 'Ubutumwa burafunze';

  @override
  String get pushOffText =>
      'Uzacikwa no kwibutswa ubukode n\'iyemezwa ry\'ubwishyu.';

  @override
  String get pushTurnOn => 'Fungura';

  @override
  String get pushStatusOn =>
      'Burafunguye: kwibutsa n\'ubwishyu bigera kuri iyi telefoni.';

  @override
  String get pushStatusOff =>
      'Burafunze: ubona ubutumwa ari uko ufunguye porogaramu gusa.';

  @override
  String get pushStatusUnavailable =>
      'Iyi telefoni ntishobora kwakira ubutumwa: ububona iyo ufunguye porogaramu.';

  @override
  String get channelMoney => 'Ubwishyu n\'amafaranga yo kwishyura';

  @override
  String get channelMoneyText =>
      'Ubwishyu bwanditswe, amafaranga yo kwishyura, ingwate n\'ibyaseswe.';

  @override
  String get channelReminders => 'Kwibutsa';

  @override
  String get channelRemindersText =>
      'Ubukode bugomba kwishyurwa, ubukode bwatinze n\'amatariki y\'amasezerano.';

  @override
  String get channelActions => 'Ibikenewe gukorwa';

  @override
  String get channelActionsText =>
      'Ibyifuzo byo kwinjira n\'amasezerano yo kwemeza.';

  @override
  String get channelAccount => 'Konti';

  @override
  String get channelAccountText =>
      'Uburenganzira bwawe, inshingano zawe n\'impinduka zitabitswe.';

  @override
  String get channelAnnouncements => 'Amatangazo';

  @override
  String get channelAnnouncementsText =>
      'Ubutumwa nyir\'inzu yandikira inyubako yawe.';

  @override
  String notifWho(String tenant, String place) {
    return '$tenant ($place)';
  }

  @override
  String get notifChargeIssued => 'Amafaranga mashya yo kwishyura';

  @override
  String notifChargeIssuedText(
    String charge,
    String amount,
    String place,
    String date,
  ) {
    return '$charge ya $amount ya $place, igomba kwishyurwa ku wa $date.';
  }

  @override
  String get notifPaymentRecorded => 'Ubwishyu bwanditswe';

  @override
  String notifPaymentRecordedText(String amount, String date, String place) {
    return '$amount yishyuwe ku wa $date kuri $place.';
  }

  @override
  String get notifReversed => 'Icyanditswe cyaseswe';

  @override
  String notifReversedText(
    String record,
    String amount,
    String place,
    String reason,
  ) {
    return '$record ya $amount ya $place yaseswe: $reason';
  }

  @override
  String get notifDeposit => 'Amakuru mashya ku ngwate';

  @override
  String notifDepositText(String entry, String amount, String place) {
    return '$entry: $amount ya $place.';
  }

  @override
  String get notifLeaseToConfirm => 'Emeza amasezerano yawe y\'ubukode';

  @override
  String notifLeaseToConfirmText(String place) {
    return 'Reba ibiri mu masezerano yawe y\'ubukode ya $place maze ubyemeze.';
  }

  @override
  String get notifLeaseConfirmed => 'Amasezerano y\'ubukode yemejwe';

  @override
  String notifLeaseConfirmedText(String tenant, String place) {
    return '$tenant yemeje amasezerano y\'ubukode ya $place.';
  }

  @override
  String get notifLeaseEnded => 'Amasezerano y\'ubukode yarangiye';

  @override
  String notifLeaseEndedText(String place, String date) {
    return 'Amasezerano yawe y\'ubukode ya $place yarangiye ku wa $date.';
  }

  @override
  String get notifJoinRequest => 'Icyifuzo gishya cyo kwinjira';

  @override
  String notifJoinRequestText(String name) {
    return '$name arasaba kwinjira nk\'umupangayi.';
  }

  @override
  String notifJoinRequestMessage(String name, String message) {
    return '$name arasaba kwinjira nk\'umupangayi: $message';
  }

  @override
  String get notifJoinAccepted => 'Icyifuzo cyemewe';

  @override
  String notifJoinAcceptedText(String organisation) {
    return '$organisation yemeye icyifuzo cyawe.';
  }

  @override
  String get notifJoinDeclined => 'Icyifuzo cyanzwe';

  @override
  String notifJoinDeclinedText(String organisation) {
    return '$organisation yanze icyifuzo cyawe.';
  }

  @override
  String get notifLandlordApproved => 'Wemerewe kuba nyir\'inzu';

  @override
  String get notifLandlordApprovedText =>
      'Ubu ushobora kongeramo inyubako zawe n\'abapangayi bawe.';

  @override
  String get notifLandlordRefused => 'Icyifuzo cyo kuba nyir\'inzu nticyemewe';

  @override
  String notifLandlordRefusedText(String reason) {
    return 'Impamvu: $reason';
  }

  @override
  String notifMemberAdded(String organisation) {
    return 'Wongewe muri $organisation';
  }

  @override
  String get notifRoleChanged => 'Inshingano zawe zahindutse';

  @override
  String notifRoleText(String organisation, String role) {
    return 'Inshingano zawe muri $organisation: $role.';
  }

  @override
  String get notifRentDue => 'Ubukode bugomba kwishyurwa uyu munsi';

  @override
  String notifRentDueText(String amount, String place) {
    return '$amount igomba kwishyurwa uyu munsi kuri $place.';
  }

  @override
  String get notifRentLate => 'Ubukode bwatinze';

  @override
  String notifRentLateText(String amount, String place, String date) {
    return '$amount ya $place ntiyishyuwe kuva ku wa $date.';
  }

  @override
  String get notifTenantLate => 'Umupangayi yatinze kwishyura';

  @override
  String get notifTenantReminded => 'Umupangayi yongeye kwibutswa';

  @override
  String notifTenantRemindedText(String amount, String place, String date) {
    return 'Yongeye kwibutswa: $amount ya $place ntiyishyuwe kuva ku wa $date.';
  }

  @override
  String get notifLeaseEnding => 'Amasezerano y\'ubukode agiye kurangira';

  @override
  String notifLeaseEndingText(String place, String date) {
    return 'Amasezerano y\'ubukode ya $place arangira ku wa $date.';
  }

  @override
  String get notifNoticeDeadline => 'Itariki ntarengwa yo kumenyesha iregereje';

  @override
  String notifNoticeDeadlineText(String place, String date) {
    return 'Umunsi wa nyuma wo kumenyesha kuri $place: $date.';
  }

  @override
  String notifAnnouncementFrom(String sender) {
    return 'Bivuye kuri $sender';
  }

  @override
  String get notifChangeRefused => 'Impinduka ntiyabitswe';

  @override
  String notifChangeRefusedText(String record) {
    return 'Impinduka wakoze utari kuri murandasi kuri $record ntiyabitswe: hari undi wayihinduye nyuma yawe.';
  }

  @override
  String get notifSomeRecord => 'icyanditswe';

  @override
  String get notifYouEntered => 'Ibyo wari wanditse';

  @override
  String get notifFieldName => 'Izina';

  @override
  String get notifFieldEndedOn => 'Yarangiye ku ya';

  @override
  String get notifApplyAgain => 'Ongera ubishyireho';

  @override
  String get notifAppliedAgain =>
      'Byongeye koherezwa. Biragaragara nyuma yo guhuza amakuru.';

  @override
  String get notifRefusedGone =>
      'Ibyo wari wanditse ntibikibitswe (iminsi 50 yarashize).';

  @override
  String get notifUnknown => 'Ubutumwa bushya';

  @override
  String get notifUnknownText => 'Vugurura porogaramu kugira ngo ububone.';

  @override
  String get notifOpen => 'Fungura';

  @override
  String get announceNew => 'Itangazo rishya';

  @override
  String get announceTo => 'Ohereza kuri';

  @override
  String get announceAllBuildings => 'Inyubako zose';

  @override
  String get announceTitleField => 'Umutwe';

  @override
  String get announceBody => 'Ubutumwa';

  @override
  String get announceSend => 'Ohereza';

  @override
  String announceConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ohereza ku bapangayi $count?',
      one: 'Ohereza ku mupangayi 1?',
    );
    return '$_temp0';
  }

  @override
  String get announceConfirmText =>
      'Abapangayi bafite porogaramu n\'amasezerano akiriho ni bo barakira. Ntirishobora guhindurwa rimaze koherezwa.';

  @override
  String get announceNobody =>
      'Nta mupangayi waho urafite porogaramu n\'amasezerano akiriho.';

  @override
  String get announceSent => 'Itangazo ryoherejwe';

  @override
  String get announceSentList => 'Amatangazo yoherejwe';

  @override
  String announceSentTo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ku bapangayi $count',
      one: 'Ku mupangayi 1',
    );
    return '$_temp0';
  }

  @override
  String get announceNoneSent => 'Nta tangazo riroherezwa';

  @override
  String get announceNeedsConnection => 'Kohereza itangazo bisaba murandasi.';

  @override
  String get navRepairs => 'Gusana';

  @override
  String get repairCategoryWater => 'Amazi n\'amatiyo';

  @override
  String get repairCategoryElectricity => 'Amashanyarazi';

  @override
  String get repairCategoryAppliances => 'Ibikoresho byo mu nzu';

  @override
  String get repairCategoryOpenings => 'Inzugi, amadirishya n\'ingufuri';

  @override
  String get repairCategoryStructure => 'Inkuta, igisenge n\'amakaro';

  @override
  String get repairCategoryPests => 'Udukoko';

  @override
  String get repairCategoryCleaning => 'Isuku n\'imyanda';

  @override
  String get repairCategorySecurity => 'Umutekano';

  @override
  String get repairCategoryOther => 'Ibindi';

  @override
  String get repairUrgencyEmergency => 'Byihutirwa cyane';

  @override
  String get repairUrgencyEmergencyHint =>
      'Hari akaga, amazi yarengeye, nta mazi cyangwa umuriro, cyangwa ntihafungika.';

  @override
  String get repairUrgencyUrgent => 'Byihutirwa';

  @override
  String get repairUrgencyUrgentHint => 'Bigomba gukorwa mu minsi mike.';

  @override
  String get repairUrgencyNormal => 'Bisanzwe';

  @override
  String get repairUrgencyNormalHint => 'Bishobora gutegereza igihe kiboneye.';

  @override
  String get repairStatusReported => 'Byatanzwe';

  @override
  String get repairStatusAssigned => 'Byahawe umuntu';

  @override
  String get repairStatusInProgress => 'Birakorwa';

  @override
  String get repairStatusDone => 'Byarangiye';

  @override
  String get repairStatusConfirmed => 'Byemejwe';

  @override
  String get repairStatusCancelled => 'Byahagaritswe';

  @override
  String repairsOpen(int count) {
    return 'Bitararangira ($count)';
  }

  @override
  String repairsClosed(int count) {
    return 'Byarangiye ($count)';
  }

  @override
  String get repairsEmptyTitle => 'Nta byo gusana';

  @override
  String get repairsEmptyText =>
      'Ibibazo byatanzwe n\'abapangayi, abakozi cyangwa wowe bigaragara hano.';

  @override
  String get myRepairsEmptyText =>
      'Tanga ikibazo cyo mu nzu yawe ukurikirane hano.';

  @override
  String get repairsNoneClosed => 'Nta byarangiye birahari.';

  @override
  String get repairReport => 'Tanga ikibazo';

  @override
  String get repairCommonAreas => 'Ahahuriweho';

  @override
  String repairReportedBy(String name, String date) {
    return 'Byatanzwe na $name ku wa $date';
  }

  @override
  String get repairFieldWhere => 'Aho ari';

  @override
  String get repairFieldCategory => 'Bijyanye n\'iki';

  @override
  String get repairFieldUrgency => 'Byihutirwa bingana iki';

  @override
  String get repairFieldDescription => 'Ikibazo ni iki';

  @override
  String get repairFieldDescriptionHint =>
      'Urugero: robine yo mu gikoni ihora iva.';

  @override
  String get repairDescriptionNeeded => 'Vuga ikibazo icyo ari cyo.';

  @override
  String get repairFieldMayEnter =>
      'Umuntu ashobora kwinjira umupangayi adahari';

  @override
  String get repairFieldMayEnterMine => 'Umuntu ashobora kwinjira ntahari';

  @override
  String get repairFieldVisitTimes => 'Igihe cyiza cyo kuza (si ngombwa)';

  @override
  String get repairFieldVisitTimesHint =>
      'Urugero: mu minsi y\'akazi nyuma ya saa kumi n\'imwe';

  @override
  String get repairEditTitle => 'Hindura amakuru';

  @override
  String get repairMayEnterNo => 'Ari uko umupangayi ahari gusa';

  @override
  String get repairAssignedTo => 'Yahawe';

  @override
  String get repairNotAssigned => 'Ntiharahabwa umuntu';

  @override
  String get repairWorkerPhone => 'Telefone';

  @override
  String get repairPhotosProblem => 'Amafoto y\'ikibazo';

  @override
  String get repairPhotosWork => 'Amafoto y\'ibyakozwe';

  @override
  String get repairHistory => 'Amateka';

  @override
  String get repairActionAssign => 'Gena uzabikora';

  @override
  String get repairActionStart => 'Tangira akazi';

  @override
  String get repairActionDone => 'Emeza ko byarangiye';

  @override
  String get repairActionConfirm => 'Byakemutse';

  @override
  String get repairActionNotFixed => 'Ntibyakemutse';

  @override
  String get repairActionCancel => 'Hagarika gusana';

  @override
  String get repairActionNote => 'Ongeraho icyitonderwa';

  @override
  String repairHistoryReported(String name) {
    return 'Byatanzwe na $name';
  }

  @override
  String repairHistoryChanged(String name) {
    return '$name yahinduye amakuru';
  }

  @override
  String repairHistoryAssigned(String name, String assignee) {
    return '$name yabihaye $assignee';
  }

  @override
  String repairHistoryStarted(String name) {
    return '$name yatangiye akazi';
  }

  @override
  String repairHistoryDone(String name) {
    return '$name yagaragaje ko byarangiye';
  }

  @override
  String repairHistoryConfirmed(String name) {
    return '$name yemeje ko byakemutse';
  }

  @override
  String repairHistoryNotFixed(String name) {
    return '$name yavuze ko bitakemutse';
  }

  @override
  String repairHistoryCancelled(String name) {
    return '$name yabihagaritse';
  }

  @override
  String repairHistoryNote(String name) {
    return '$name yongeyeho icyitonderwa';
  }

  @override
  String get repairYou => 'Wowe';

  @override
  String repairRating(int rating) {
    return 'Amanota: $rating kuri 5';
  }

  @override
  String get repairWhy => 'Vuga impamvu';

  @override
  String get repairWhyNeeded => 'Vuga impamvu.';

  @override
  String get repairDoneNote => 'Ibyakozwe (si ngombwa)';

  @override
  String get repairAssignTitle => 'Ni nde uzabikora?';

  @override
  String get repairAssignMember => 'Umuntu wo mu ikipe yawe';

  @override
  String get repairAssignWorker => 'Umuntu wo hanze';

  @override
  String get repairWorkerName => 'Izina';

  @override
  String get repairWorkerNameNeeded => 'Andika izina rye.';

  @override
  String get repairWorkerPhoneOptional => 'Telefone (si ngombwa)';

  @override
  String get repairChooseMember => 'Hitamo umuntu.';

  @override
  String get repairConfirmTitle => 'Byakemutse?';

  @override
  String get repairRateLabel => 'Akazi kagenze gate? (si ngombwa)';

  @override
  String repairStars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Inyenyeri $count',
      one: 'Inyenyeri 1',
    );
    return '$_temp0';
  }

  @override
  String get repairCommentOptional => 'Igitekerezo (si ngombwa)';

  @override
  String get repairCancelTitle => 'Uhagarike uku gusana?';

  @override
  String get repairNotFixedTitle => 'Ni iki kikiri ikibazo?';

  @override
  String get repairDoneTitle => 'Wemeze ko gusana byarangiye?';

  @override
  String get repairCosts => 'Ibiguzi';

  @override
  String get repairCostsTotal => 'Igiteranyo';

  @override
  String get repairCostRecord => 'Andika ikiguzi';

  @override
  String get repairCostTitle => 'Ikiguzi cyo gusana';

  @override
  String get repairCostPaidTo => 'Yishyuwe (si ngombwa)';

  @override
  String get repairCostReverseTitle => 'Gusesa iki kiguzi?';

  @override
  String get repairCostsNone => 'Nta kiguzi cyanditswe.';

  @override
  String tenantHomeRepairs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Gusana $count kurakomeje',
      one: 'Gusana 1 kurakomeje',
    );
    return '$_temp0';
  }

  @override
  String get repairTenantDoneHint =>
      'Akazi kagaragajwe ko karangiye. Byakemutse?';

  @override
  String get channelRepairs => 'Gusana';

  @override
  String get channelRepairsText => 'Ibyifuzo byo gusana n\'aho bigeze.';

  @override
  String get notifRepairReported => 'Icyifuzo gishya cyo gusana';

  @override
  String get notifRepairEmergency => 'Icyifuzo cyo gusana cyihutirwa cyane';

  @override
  String notifRepairReportedText(String category, String place, String name) {
    return '$category kuri $place, byatanzwe na $name.';
  }

  @override
  String notifRepairLoggedText(String category, String place) {
    return 'Nyir\'inzu yanditse ikibazo cyo gusana kikureba: $category kuri $place.';
  }

  @override
  String get notifRepairChanged => 'Amakuru yo gusana yahinduwe';

  @override
  String notifRepairChangedText(String category, String place, String name) {
    return '$category kuri $place: $name yahinduye amakuru.';
  }

  @override
  String get notifRepairAssigned => 'Wahawe ibyo gusana';

  @override
  String notifRepairPlaceText(String category, String place) {
    return '$category kuri $place.';
  }

  @override
  String get notifRepairMoved => 'Gusana byahawe undi muntu';

  @override
  String notifRepairMovedText(String category, String place, String assignee) {
    return '$category kuri $place ubu byahawe $assignee.';
  }

  @override
  String get notifRepairTenantAssigned => 'Gusana kwawe kwahawe umuntu';

  @override
  String notifRepairTenantAssignedText(
    String assignee,
    String category,
    String place,
  ) {
    return '$assignee ni we uzakora $category kuri $place.';
  }

  @override
  String get notifRepairStarted => 'Gusana byatangiye';

  @override
  String get notifRepairDone => 'Gusana byagaragajwe ko byarangiye';

  @override
  String notifRepairDoneByText(String category, String place, String name) {
    return '$category kuri $place, na $name.';
  }

  @override
  String get notifRepairDoneTenant => 'Gusana byarangiye: byakemutse?';

  @override
  String notifRepairDoneTenantText(String category, String place) {
    return '$category kuri $place. Byemeze, cyangwa uvuge ko bitakemutse.';
  }

  @override
  String get notifRepairConfirmed => 'Gusana byemejwe';

  @override
  String notifRepairConfirmedText(String category, String place) {
    return '$category kuri $place: umupangayi yemeje ko byakemutse.';
  }

  @override
  String get notifRepairNotFixed => 'Gusana ntibyakemutse';

  @override
  String notifRepairNoteText(String category, String place, String note) {
    return '$category kuri $place: $note';
  }

  @override
  String get notifRepairCancelled => 'Gusana byahagaritswe';

  @override
  String get notifRepairNote => 'Icyitonderwa gishya ku gusana';

  @override
  String get notifRepairPhotos => 'Amafoto mashya yo gusana';

  @override
  String notifRepairPhotosText(String name, String category, String place) {
    return '$name yongeyeho amafoto: $category kuri $place.';
  }

  @override
  String get notifRepairRefused => 'Ibyo wakoze ku gusana ntibyabitswe';

  @override
  String notifRepairRefusedText(
    String category,
    String place,
    String status,
    String action,
  ) {
    return '$category kuri $place ubu biri kuri \"$status\": \"$action\" wakoze nta murandasi ntibyabitswe.';
  }

  @override
  String get notifExpenseRecorded => 'Ikiguzi cyanditswe';

  @override
  String notifExpenseRecordedText(
    String amount,
    String category,
    String place,
  ) {
    return '$amount byishyuwe kuri $category kuri $place.';
  }

  @override
  String get repairFieldBuilding => 'Inyubako';

  @override
  String get repairSend => 'Ohereza';

  @override
  String get repairDetails => 'Amakuru';

  @override
  String get repairGone => 'Uku gusana ntikukiri hano.';

  @override
  String get repairAccess => 'Kwinjira';

  @override
  String get repairSeeAll => 'Reba ibyo gusana';

  @override
  String get channelTasks => 'Imirimo';

  @override
  String get channelTasksText =>
      'Imirimo uhawe, n\'igihe yakozwe cyangwa igomba gukorwa.';

  @override
  String get notifMemberInvited => 'Waratumiwe';

  @override
  String notifMemberInvitedText(String organisation, String role) {
    return '$organisation igutumiye kwinjira nka $role. Subiza muri Igenamiterere.';
  }

  @override
  String get notifMemberJoined => 'Umunyamuryango mushya w\'itsinda';

  @override
  String notifMemberJoinedText(String name, String role) {
    return '$name yinjiye nka $role.';
  }

  @override
  String get notifBuildingsChanged => 'Inyubako ukoreramo zahindutse';

  @override
  String notifBuildingsChangedText(String organisation) {
    return '$organisation yahinduye inyubako ukoreramo.';
  }

  @override
  String get notifTaskAssigned => 'Umurimo mushya';

  @override
  String notifTaskAssignedText(String name, String title, String place) {
    return '$name yaguhaye umurimo: $title ($place).';
  }

  @override
  String get notifTaskChanged => 'Umurimo wahinduwe';

  @override
  String notifTaskChangedText(String name, String title, String place) {
    return '$name yahinduye $title ($place).';
  }

  @override
  String get notifTaskDone => 'Umurimo warangiye';

  @override
  String notifTaskDoneText(String name, String title, String place) {
    return '$name yarangije $title ($place).';
  }

  @override
  String get notifTaskReopened => 'Umurimo wongeye gufungurwa';

  @override
  String notifTaskReopenedText(String name, String title, String place) {
    return '$name yongeye gufungura $title ($place).';
  }

  @override
  String get notifTaskCancelled => 'Umurimo wahagaritswe';

  @override
  String notifTaskCancelledText(String name, String title, String place) {
    return '$name yahagaritse $title ($place).';
  }

  @override
  String get notifTaskDue => 'Umurimo ugomba gukorwa uyu munsi';

  @override
  String notifTaskDueText(String title, String place) {
    return '$title ($place) igomba gukorwa uyu munsi.';
  }

  @override
  String get notifTaskOverdue => 'Umurimo warengeje igihe';

  @override
  String notifTaskOverdueText(String title, String place, String date) {
    return '$title ($place) yagombaga gukorwa ku wa $date.';
  }

  @override
  String get navMyWork => 'Akazi kanjye';

  @override
  String get tasksGive => 'Tanga umurimo';

  @override
  String tasksOpen(int count) {
    return 'Ikomeje ($count)';
  }

  @override
  String tasksClosed(int count) {
    return 'Yarangiye ($count)';
  }

  @override
  String get tasksEmptyTitle => 'Nta mirimo irahari';

  @override
  String get tasksEmptyText =>
      'Ha itsinda ryawe imirimo yo gukora, ifite itariki n\'amafoto y\'akazi kakozwe.';

  @override
  String get tasksNoneClosed => 'Nta murimo urarangira';

  @override
  String get taskEditTitle => 'Hindura umurimo';

  @override
  String get taskFieldTitle => 'Igikwiye gukorwa';

  @override
  String get taskFieldDetails => 'Ibisobanuro (si ngombwa)';

  @override
  String get taskFieldAssignee => 'Uhabwa';

  @override
  String get taskFieldDue => 'Itariki ntarengwa (si ngombwa)';

  @override
  String get taskFieldPhotoNeeded => 'Hakenewe ifoto y\'akazi kakozwe';

  @override
  String get taskFieldGivenBy => 'Yatanzwe na';

  @override
  String get taskStatusOpen => 'Urakomeje';

  @override
  String get taskStatusDone => 'Warangiye';

  @override
  String get taskStatusCancelled => 'Wahagaritswe';

  @override
  String taskDueOn(String date) {
    return 'Ugomba gukorwa ku wa $date';
  }

  @override
  String get taskOverdue => 'Warengeje igihe';

  @override
  String get taskActionDone => 'Emeza ko wakozwe';

  @override
  String get taskActionReopen => 'Ongera ufungure';

  @override
  String get taskActionCancel => 'Hagarika umurimo';

  @override
  String get taskReopenTitle => 'Wongere ufungure umurimo?';

  @override
  String get taskCancelTitle => 'Uhagarike umurimo?';

  @override
  String get taskPhotoFirst => 'Banza wongereho ifoto y\'akazi kakozwe.';

  @override
  String get taskPhotosTitle => 'Amafoto y\'akazi';

  @override
  String get taskGone => 'Uyu murimo ntukiri hano.';

  @override
  String taskHistoryCreated(String name, String assignee) {
    return '$name yawuhaye $assignee';
  }

  @override
  String taskHistoryChanged(String name) {
    return '$name yahinduye ibisobanuro';
  }

  @override
  String taskHistoryDone(String name) {
    return '$name yemeje ko wakozwe';
  }

  @override
  String taskHistoryReopened(String name) {
    return '$name yongeye kuwufungura';
  }

  @override
  String taskHistoryCancelled(String name) {
    return '$name yawuhagaritse';
  }

  @override
  String myWorkTasks(int count) {
    return 'Imirimo ($count)';
  }

  @override
  String myWorkRepairs(int count) {
    return 'Gusana ($count)';
  }

  @override
  String get myWorkEmpty => 'Nta kintu cyo gukora ubu.';

  @override
  String get teamTitle => 'Itsinda';

  @override
  String get teamInvite => 'Tumira';

  @override
  String get teamInvitations => 'Ubutumire';

  @override
  String teamInvitationPending(String date) {
    return 'Bitegerejwe kugeza ku wa $date';
  }

  @override
  String get teamInvitationExpired => 'Bwarangiye';

  @override
  String get teamInvitationDeclined => 'Bwanzwe';

  @override
  String get teamCancelInvitation => 'Hagarika ubutumire';

  @override
  String teamBuildingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Inyubako $count',
      one: 'Inyubako 1',
      zero: 'Nta nyubako',
    );
    return '$_temp0';
  }

  @override
  String get inviteMemberTitle => 'Tumira umuntu';

  @override
  String get inviteContact => 'Nimero ya telefone cyangwa imeri';

  @override
  String get inviteContactHint => 'Yemera amaze kwinjira ayikoresheje.';

  @override
  String get inviteRole => 'Inshingano';

  @override
  String get inviteJobTitle => 'Akazi (si ngombwa)';

  @override
  String get inviteBuildings => 'Inyubako azakoreramo';

  @override
  String get inviteSend => 'Ohereza ubutumire';

  @override
  String inviteSent(String contact) {
    return 'Ubutumire bwoherejwe. Musabe gufungura porogaramu no kwinjira akoresheje $contact.';
  }

  @override
  String get jobCaretaker => 'Umukozi wita ku nyubako';

  @override
  String get jobSecurity => 'Umurinzi';

  @override
  String get jobCleaner => 'Umukozi w\'isuku';

  @override
  String get jobAccountant => 'Umucungamari';

  @override
  String get jobOther => 'Ibindi';

  @override
  String get memberNoBuildings =>
      'Nta nyubako arahabwa: abona imirimo n\'ibyo gusana bimureba gusa.';

  @override
  String get memberGone => 'Uyu muntu ntakiri mu itsinda.';

  @override
  String get memberRemove => 'Mukure mu itsinda';

  @override
  String memberRemoveTitle(String name) {
    return 'Ukure $name mu itsinda?';
  }

  @override
  String myInvitationTitle(String organisation) {
    return 'Ubutumire bwa $organisation';
  }

  @override
  String myInvitationText(String name, String role) {
    return '$name agutumiye kwinjira nka $role.';
  }

  @override
  String get myInvitationAccept => 'Emera';

  @override
  String get myInvitationDecline => 'Hakana';

  @override
  String get navExpenses => 'Ibyasohotse';

  @override
  String get allBuildings => 'Inyubako zose';

  @override
  String get allCategories => 'Ibyiciro byose';

  @override
  String get periodLabel => 'Igihe';

  @override
  String get periodThisMonth => 'Uku kwezi';

  @override
  String get periodLastMonth => 'Ukwezi gushize';

  @override
  String get periodLastThreeMonths => 'Amezi 3 ashize';

  @override
  String get periodThisYear => 'Uyu mwaka';

  @override
  String get periodChoose => 'Hitamo amatariki';

  @override
  String get periodTooLong => 'Hitamo igihe kitarenze umwaka umwe.';

  @override
  String get unitLet => 'Gikodeshwa';

  @override
  String get dashboardDueThisMonth => 'Ibyishyurwa uku kwezi';

  @override
  String dashboardPaidOf(String amount) {
    return '$amount byamaze kwishyurwa';
  }

  @override
  String dashboardReceived(String amount) {
    return 'Byakiriwe uku kwezi: $amount';
  }

  @override
  String get dashboardOccupancy => 'Ibice bikodeshwa';

  @override
  String dashboardLetOf(int let, int total) {
    return '$let kuri $total';
  }

  @override
  String get dashboardNoBuildings => 'Nta nyubako uragira';

  @override
  String get dashboardNoBuildingsText =>
      'Ongeraho inyubako zawe muri Imitungo kugira ngo urebe hano ubukode n\'ibice byawe.';

  @override
  String get dashboardNothingNeedsAttention => 'Nta kintu gikeneye kwitabwaho';

  @override
  String attentionRepairUnassigned(String urgency) {
    return '$urgency · nta wuhawe aka kazi';
  }

  @override
  String attentionTaskOverdue(int days, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Byatinze iminsi $days',
      one: 'Byatinze umunsi 1',
    );
    return '$_temp0, byari biteganyijwe ku ya $date';
  }

  @override
  String get attentionJoinRequest => 'Arasaba kuba umupangayi';

  @override
  String get moneyPaidOutThisMonth => 'Ayasohotse uku kwezi';

  @override
  String get moneyPaidOutInAll => 'Ibyasohotse byose hamwe';

  @override
  String get seeExpenses => 'Reba ibyasohotse';

  @override
  String get recordExpense => 'Andika ikiguzi';

  @override
  String get expenseCategory => 'Icyiciro';

  @override
  String get expenseCategoryNeeded => 'Hitamo icyiciro.';

  @override
  String get expenseCategoryRepairs => 'Gusana';

  @override
  String get expenseCategoryStaff => 'Imishahara y\'abakozi';

  @override
  String get expenseCategoryCleaning => 'Isuku';

  @override
  String get expenseCategorySecurity => 'Umutekano';

  @override
  String get expenseCategoryUtilities => 'Amazi n\'amashanyarazi';

  @override
  String get expenseCategoryInsurance => 'Ubwishingizi';

  @override
  String get expenseCategoryTaxesAndFees => 'Imisoro n\'amahoro';

  @override
  String get expenseCategoryOther => 'Ibindi';

  @override
  String get expenseBuilding => 'Inyubako';

  @override
  String get expenseUnit => 'Igice';

  @override
  String get expenseWholeBuilding => 'Inyubako yose';

  @override
  String get expenseDetails => 'Ibisobanuro';

  @override
  String get expensePaidTo => 'Yishyuwe';

  @override
  String get expenseNote => 'Icyitonderwa';

  @override
  String get expenseSeeRepair => 'Reba igikorwa cyo gusana';

  @override
  String get expenseReceiptPhotos => 'Amafoto y\'inyemezabwishyu';

  @override
  String get expenseNoReceipt => 'Nta foto y\'inyemezabwishyu.';

  @override
  String get expenseGone => 'Iki kiguzi ntikikiri hano.';

  @override
  String get noExpensesYet => 'Nta kiguzi kiranditswe';

  @override
  String get noExpensesYetText =>
      'Andika ibyo wishyura ku nyubako zawe: gusana, imishahara, isuku n\'ibindi.';

  @override
  String get noExpensesFound => 'Nta kiguzi kuri aya mahitamo';

  @override
  String get reportCharged => 'Byasabwe kwishyurwa';

  @override
  String get reportChargedTotal => 'Inyungu zasabwe kwishyurwa';

  @override
  String get reportChargedNote =>
      'Amafaranga abarwa ku munsi yasabweho, hakuwemo iminsi isubijwe n\'ibyaseswe. Ingwate zirabikwa, si inyungu: ibyakuwe ku ngwate bigumishijwe ni byo byonyine bibarwa. Ibyari bisanzwe bibereyemo ntibibarwa.';

  @override
  String get reportDepositDeductions => 'Ibyakuwe ku ngwate bigumishijwe';

  @override
  String get reportMoneyInOut => 'Ayinjiye n\'ayasohotse';

  @override
  String get reportReceived => 'Byakiriwe ku bapangayi';

  @override
  String get reportPaidOut => 'Ayasohotse';

  @override
  String get reportNet => 'Ayinjiye ukuyemo ayasohotse';

  @override
  String get reportNothing => 'Nta byasabwe kwishyurwa muri iki gihe.';

  @override
  String get statementTitle => 'Raporo y\'imari';

  @override
  String get statementText =>
      'Igihe n\'inyubako bimwe muri PDF: umwenda wa buri mupangayi, inyungu, ayasohotse n\'igisigaye.';

  @override
  String get statementOpen => 'Fungura raporo';

  @override
  String get statementShare => 'Sangiza';

  @override
  String get updateAppTitle => 'Vugurura porogaramu';

  @override
  String get updateAppMessage =>
      'Iyi verisiyo ya porogaramu irashaje cyane ku buryo idashobora gukomeza gukora. Yivugurure uyikuye mu iduka rya porogaramu. Ibyo wahinduye nta interineti bigumye kuri iyi telefone kandi bizoherezwa nyuma yo kuvugurura.';

  @override
  String get updateAppOpenStore => 'Fungura iduka';

  @override
  String get updateAppCheckAgain => 'Ongera urebe';

  @override
  String get navFailures => 'Failures';

  @override
  String get navAppVersions => 'App versions';

  @override
  String get navLandlordApprovals => 'Landlord approvals';

  @override
  String get navTeam => 'Team';

  @override
  String get consoleSignInTitle => 'Platform console sign-in';

  @override
  String get consoleSignInIntro =>
      'Your phone number or email and your password. A code is then sent to the same phone or email.';

  @override
  String get consolePhoneOrEmail => 'Phone number or email';

  @override
  String get consolePassword => 'Password';

  @override
  String get consoleNoPasswordYet => 'First sign-in, or a new password?';

  @override
  String get consoleWrongPassword =>
      'The phone number, email or password is wrong.';

  @override
  String get consoleTooManyTries =>
      'Too many wrong passwords. Wait, then try again.';

  @override
  String get consolePasswordSetupTitle => 'Choose a password';

  @override
  String get consolePasswordSetupIntro =>
      'Your phone number or email. A code is sent to it if it belongs to a team member who has no password yet.';

  @override
  String consolePasswordSetupCodeSent(String destination) {
    return 'If $destination belongs to a team member without a password, a 6-digit code was sent to it. Type it here with the password you choose.';
  }

  @override
  String get consoleNewPassword => 'New password';

  @override
  String get consolePasswordAgain => 'The same password again';

  @override
  String get consolePasswordsDiffer => 'The two passwords are different.';

  @override
  String consolePasswordRule(int count) {
    return 'At least $count characters.';
  }

  @override
  String get consoleChoosePassword => 'Choose this password';

  @override
  String get consoleCurrentPassword => 'Current password';

  @override
  String get consoleChangePassword => 'Change password';

  @override
  String get consolePasswordChanged =>
      'Password changed. Your other sessions have ended.';

  @override
  String get consoleLoadMore => 'Load more';

  @override
  String get consoleAccount => 'Account';

  @override
  String get consoleAccounts => 'Accounts';

  @override
  String get consoleLandlords => 'Landlords';

  @override
  String get consoleOrganisations => 'Organisations';

  @override
  String get consoleBuildings => 'Buildings';

  @override
  String get consoleUnits => 'Units';

  @override
  String get consoleUnitsLet => 'Units let';

  @override
  String get consoleTenants => 'Tenant records';

  @override
  String get consoleActivePeople => 'People active (30 days)';

  @override
  String consoleActiveRecently(String today, String week) {
    return '$today today, $week in the last 7 days';
  }

  @override
  String get consoleGrowth => 'Growth, month by month';

  @override
  String get consoleGrowthShows => 'Show';

  @override
  String get consoleSignUps => 'Sign-ups';

  @override
  String get consoleActiveCountedDaily =>
      'People active are counted each night, from the first night the platform kept the count.';

  @override
  String get consolePlatformEarnings => 'Platform earnings';

  @override
  String get consolePlatformFees => 'Platform fees';

  @override
  String get consoleSubscriptions => 'Subscriptions';

  @override
  String get consoleStartsWithPayments => 'Starts with online payments';

  @override
  String get consoleInAppPayments => 'Payments made in the app';

  @override
  String get consoleRentRecorded => 'Rent recorded, month by month';

  @override
  String get consoleNothingRecorded => 'Nothing recorded';

  @override
  String consoleLandlordsRecording(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count landlords recorded payments',
      one: '1 landlord recorded payments',
    );
    return '$_temp0';
  }

  @override
  String get consoleErrorStatus => 'Showing';

  @override
  String get consoleErrorsOpen => 'Open';

  @override
  String get consoleErrorsResolved => 'Resolved';

  @override
  String get consoleErrorSource => 'From';

  @override
  String get consoleAllSources => 'All';

  @override
  String get consoleSourceServer => 'Server';

  @override
  String get consoleSourceAndroid => 'Android';

  @override
  String get consoleSourceIos => 'iOS';

  @override
  String get consoleSourceWeb => 'Web console';

  @override
  String get consoleNoOpenErrors => 'No open errors';

  @override
  String get consoleNoErrors => 'No errors';

  @override
  String consoleLastSeen(String when) {
    return 'Last seen $when';
  }

  @override
  String get consoleCameBack => 'Came back';

  @override
  String get consoleLatestOccurrences => 'Latest occurrences';

  @override
  String get consoleMarkResolved => 'Mark resolved';

  @override
  String get consoleReopen => 'Open again';

  @override
  String get consoleWhere => 'Where';

  @override
  String get consoleOccurrences => 'Occurrences';

  @override
  String get consoleFirstSeen => 'First seen';

  @override
  String get consoleLastSeenLabel => 'Last seen';

  @override
  String get consoleResolved => 'Resolved';

  @override
  String consoleRequestId(String id) {
    return 'Request $id';
  }

  @override
  String get consoleRequestIdLabel => 'Request ID';

  @override
  String get consolePeriod => 'Period';

  @override
  String get consoleLastDay => 'Last 24 hours';

  @override
  String get consoleLastWeek => 'Last 7 days';

  @override
  String get consoleRequests => 'Requests';

  @override
  String get consoleServerErrors => 'Server errors';

  @override
  String get consoleDatabaseSize => 'Database size';

  @override
  String get consoleDatabaseConnections => 'Database connections';

  @override
  String get consoleEndpoints => 'Endpoints, where the most time went first';

  @override
  String get consoleEndpoint => 'Endpoint';

  @override
  String get consoleAverage => 'Average';

  @override
  String get consoleMedian => 'Median';

  @override
  String get consoleP95 => '95%';

  @override
  String get consoleSlowest => 'Slowest';

  @override
  String get consoleOverFiveSeconds => 'over 5 s';

  @override
  String get consoleNoRequests => 'No requests in this period.';

  @override
  String get consoleLargestTables => 'Largest tables';

  @override
  String get consoleSlowRequests => 'Slow requests';

  @override
  String get consoleNoSlowRequests => 'No slow requests';

  @override
  String get consoleJobs => 'Scheduled jobs';

  @override
  String get consoleLate => 'Late';

  @override
  String get consoleFailed => 'Failed';

  @override
  String get consoleRunning => 'Running';

  @override
  String get consoleOk => 'OK';

  @override
  String get consoleNeverRan => 'Never ran';

  @override
  String consoleLastStarted(String when) {
    return 'Last started $when';
  }

  @override
  String consoleFailuresInARow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Failed $count times in a row',
      one: 'Failed once',
    );
    return '$_temp0';
  }

  @override
  String get consoleBackups => 'Backups';

  @override
  String get consoleNoBackupRecorded => 'No backup recorded yet.';

  @override
  String get consoleLastBackup => 'Last backup';

  @override
  String get consoleBackupResult => 'Result';

  @override
  String get consoleSize => 'Size';

  @override
  String get consoleNote => 'Note';

  @override
  String consoleUndeliveredNotifications(int days) {
    return 'Notifications not delivered (last $days days)';
  }

  @override
  String get consoleTooOldToSend => 'Too old to send';

  @override
  String get consoleNoDevice => 'No device';

  @override
  String get consoleRefusedChanges => 'Refused offline changes';

  @override
  String get consoleSeeAll => 'See all';

  @override
  String get consoleLast30Days => 'Last 30 days';

  @override
  String get consoleServer => 'Server';

  @override
  String get consoleDiskFree => 'Disk free';

  @override
  String get consoleMemoryAvailable => 'Memory available';

  @override
  String get consoleLoad => 'Load (1, 5, 15 minutes)';

  @override
  String get consoleUptime => 'Running for';

  @override
  String consoleDaysHours(int days, int hours) {
    return '$days d $hours h';
  }

  @override
  String get consoleNotOnThisSystem => 'Not available on this system';

  @override
  String get consoleNoRefusedChanges => 'No refused changes';

  @override
  String consoleTyped(String name) {
    return 'What $name typed';
  }

  @override
  String get consoleServerHad => 'What the server had then';

  @override
  String get consoleSetMinimum => 'Set the minimum';

  @override
  String get consoleMinimumVersion => 'Minimum version';

  @override
  String consoleMinimumSet(String version, String day) {
    return '$version, since $day';
  }

  @override
  String get consoleNoMinimum => 'None';

  @override
  String get consoleNewestBuild => 'Newest build in use';

  @override
  String consoleWeekOf(String day) {
    return 'Week of $day';
  }

  @override
  String consoleDevices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count devices',
      one: '1 device',
    );
    return '$_temp0';
  }

  @override
  String get consoleVersionsInUse => 'Versions in use';

  @override
  String get consoleNotCountedYet =>
      'Not counted yet: the count runs every Monday morning.';

  @override
  String get consoleVersionNotReported => 'Version not reported yet';

  @override
  String consoleMinimumFor(String platform) {
    return 'Minimum version for $platform';
  }

  @override
  String get consoleMinimumWarning =>
      'Apps older than this build stop working and ask to be updated. What their users changed offline stays on their phones until they update.';

  @override
  String get consoleBuildNumber => 'Build number';

  @override
  String get consoleNoBuildReported =>
      'No device has reported its version yet.';

  @override
  String consoleNewestBuildIs(int build) {
    return 'The newest build in use is $build.';
  }

  @override
  String get consoleAboveNewest =>
      'No device has reached this build yet: it would stop every phone.';

  @override
  String get consoleVersionName => 'Version name, as people see it';

  @override
  String get consoleRemoveMinimum => 'Remove the minimum';

  @override
  String get consoleWaiting => 'Waiting';

  @override
  String get consoleApproved => 'Approved';

  @override
  String get consoleRejected => 'Rejected';

  @override
  String get consoleWithdrawn => 'Withdrawn';

  @override
  String get consoleApprove => 'Approve';

  @override
  String get consoleReject => 'Reject';

  @override
  String consoleApproveTitle(String organisation) {
    return 'Approve $organisation?';
  }

  @override
  String get consoleApproveMessage =>
      'This creates the landlord\'s organisation and opens their landlord portal.';

  @override
  String consoleRejectTitle(String organisation) {
    return 'Reject $organisation?';
  }

  @override
  String get consoleRejectReason => 'Why (the applicant sees this)';

  @override
  String consoleUnitsInArea(int count, String area) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count units',
      one: '1 unit',
    );
    return '$_temp0 in $area';
  }

  @override
  String consoleAskedOn(String when) {
    return 'Asked $when';
  }

  @override
  String get consoleRegisteredByTeam => 'Registered by the platform team';

  @override
  String consoleReviewed(String when, String who) {
    return 'Reviewed $when by $who';
  }

  @override
  String get consoleRegisterLandlord => 'Register a landlord';

  @override
  String get consoleShowing => 'Showing';

  @override
  String get consoleNoneWaiting => 'No request is waiting';

  @override
  String get consoleNoApplications => 'No requests with this status';

  @override
  String get consoleRegisterIntro =>
      'Registers the landlord and approves them at once. Their account is made when the phone number or email is new.';

  @override
  String get consoleFullName => 'Full name';

  @override
  String get consoleOrganisationName => 'Organisation name';

  @override
  String get consoleUnitCount => 'About how many units';

  @override
  String get consoleArea => 'Where their properties are';

  @override
  String get consoleRegister => 'Register';

  @override
  String get consoleSearchLabel => 'Search';

  @override
  String get consoleSearchHelp =>
      'People by name, or by their full phone number or email; buildings by name or address; payments by receipt number or reference; charges by number.';

  @override
  String get consoleNothingFound => 'Nothing found';

  @override
  String get consolePeople => 'People';

  @override
  String get consolePayments => 'Payments';

  @override
  String get consoleCharges => 'Charges';

  @override
  String consoleJoined(String day) {
    return 'Joined $day';
  }

  @override
  String get consoleDeleted => 'Deleted';

  @override
  String get consoleSuspended => 'Suspended';

  @override
  String get consolePlatformTeam => 'Platform team';

  @override
  String get consoleReversed => 'Reversed';

  @override
  String get consolePerson => 'Person';

  @override
  String get consoleShowContact => 'Show';

  @override
  String get consoleAccountStatus => 'Status';

  @override
  String get consoleActive => 'Active';

  @override
  String consoleDeletionAsked(String day) {
    return 'Deletion asked on $day';
  }

  @override
  String get consoleJoinedLabel => 'Joined';

  @override
  String get consoleLastSignIn => 'Last sign-in';

  @override
  String get consoleNever => 'Never';

  @override
  String get consoleRoles => 'Where they work or rent';

  @override
  String consoleLandlordRequest(String name) {
    return 'Landlord request: $name';
  }

  @override
  String get consoleNoRoles => 'Not a landlord, tenant or staff member.';

  @override
  String get consoleDevicesTitle => 'Signed-in devices';

  @override
  String consoleLastUsed(String when) {
    return 'Last used $when';
  }

  @override
  String get consoleNoDevices => 'No signed-in device.';

  @override
  String get consoleBuilding => 'Building';

  @override
  String get consoleAddress => 'Address';

  @override
  String get consoleLandmark => 'Landmark';

  @override
  String get consoleExpenses => 'Expenses';

  @override
  String get consoleNoneYet => 'None yet';

  @override
  String get consoleLease => 'Lease';

  @override
  String get consoleOrganisation => 'Organisation';

  @override
  String get consoleRent => 'Rent';

  @override
  String consoleRentEvery(String amount, int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: '$amount every $months months',
      one: '$amount a month',
    );
    return '$_temp0';
  }

  @override
  String get consoleStarts => 'Starts';

  @override
  String get consoleEnds => 'Ends';

  @override
  String get consoleDepositEntries => 'Deposit entries';

  @override
  String get consolePayment => 'Payment';

  @override
  String get consoleCharge => 'Charge';

  @override
  String get consolePaidOn => 'Paid on';

  @override
  String get consoleDueOn => 'Due on';

  @override
  String get consoleOpen => 'Open';

  @override
  String consoleSince(String day) {
    return 'since $day';
  }

  @override
  String get consoleReverse => 'Reverse';

  @override
  String get consoleReverseTitle => 'Reverse this record?';

  @override
  String get consoleReverseReason => 'Why (the people involved are told)';

  @override
  String consoleReversedOn(String day, String reason) {
    return 'Reversed on $day: $reason';
  }

  @override
  String get consoleAction => 'Action';

  @override
  String get consoleAllActions => 'All actions';

  @override
  String get consoleOnOrAfter => 'From';

  @override
  String get consoleOnOrBefore => 'To';

  @override
  String get consoleNothingLogged => 'Nothing logged';

  @override
  String get consoleThePlatform => 'The platform';

  @override
  String get consoleWhen => 'When';

  @override
  String get consoleWho => 'Who';

  @override
  String get consoleRecord => 'Record';

  @override
  String get consoleAmount => 'Amount';

  @override
  String get consoleAddressIp => 'Internet address';

  @override
  String get consoleOwner => 'Owner';

  @override
  String get consoleSupport => 'Support';

  @override
  String get consoleFoundingOwner => 'Founding owner';

  @override
  String get consoleNoPasswordYetShort => 'No password yet';

  @override
  String consoleLastSignedIn(String when) {
    return 'Last signed in $when';
  }

  @override
  String get consoleNeverSignedIn => 'Never signed in';

  @override
  String get consoleAddMember => 'Add a member';

  @override
  String get consoleAddMemberIntro =>
      'They sign in with this phone number or email: at their first sign-in, a code proves it is theirs and they choose a password. An account that works in or rents from an organisation cannot join the team.';

  @override
  String get consoleRole => 'Role';

  @override
  String get consoleOwnerCan =>
      'Owners do everything, including reversing money records and setting the minimum app version.';

  @override
  String get consoleSupportCan =>
      'Support members see every page, approve landlords, resolve errors and show contacts, but cannot reverse money records or set the minimum app version.';

  @override
  String get consoleMakeOwner => 'Make an owner';

  @override
  String get consoleMakeSupport => 'Make support';

  @override
  String get consoleResetSignIn => 'Reset sign-in';

  @override
  String consoleResetSignInMessage(String name) {
    return '$name\'s sessions end, and a new password is chosen at the next sign-in, after a code.';
  }

  @override
  String get consoleRemoveFromTeam => 'Remove from the team';

  @override
  String consoleRemoveMessage(String name) {
    return '$name can no longer sign in to the console. The account itself stays.';
  }
}
