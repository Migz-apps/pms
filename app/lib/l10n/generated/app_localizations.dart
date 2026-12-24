import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_rw.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
    Locale('rw'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'PMS'**
  String get appTitle;

  /// No description provided for @serverUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the server.'**
  String get serverUnreachable;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccount;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @languageFirstLaunchIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose the language for the app. You can change it later in Settings.'**
  String get languageFirstLaunchIntro;

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @syncTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get syncTitle;

  /// When the phone last exchanged data with the server.
  ///
  /// In en, this message translates to:
  /// **'Last synced {time}'**
  String syncLastSynced(String time);

  /// No description provided for @syncNever.
  ///
  /// In en, this message translates to:
  /// **'Not synced yet'**
  String get syncNever;

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// No description provided for @syncFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sync. The app will try again.'**
  String get syncFailed;

  /// Placeholder for the day in a date format hint, as in DD/MM/YYYY.
  ///
  /// In en, this message translates to:
  /// **'DD'**
  String get dateDayLetters;

  /// Placeholder for the month in a date format hint.
  ///
  /// In en, this message translates to:
  /// **'MM'**
  String get dateMonthLetters;

  /// Placeholder for the four-digit year in a date format hint.
  ///
  /// In en, this message translates to:
  /// **'YYYY'**
  String get dateYearLetters;

  /// Shown when a typed date cannot be read.
  ///
  /// In en, this message translates to:
  /// **'Enter a date as {format}.'**
  String dateInvalid(String format);

  /// No description provided for @appearanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceTitle;

  /// Follow the phone's light or dark setting.
  ///
  /// In en, this message translates to:
  /// **'Same as phone'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// Rent status of a unit: fully paid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get rentPaid;

  /// Rent status of a unit: part of the rent was paid.
  ///
  /// In en, this message translates to:
  /// **'Partly paid'**
  String get rentPartial;

  /// Rent status of a unit: payment is overdue.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get rentLate;

  /// Rent status of a unit: nobody rents it.
  ///
  /// In en, this message translates to:
  /// **'Vacant'**
  String get rentVacant;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Button that opens a calendar next to a date field.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get datePick;

  /// Shown on pages that are not built yet.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// Name of the web app the platform team uses to run the platform.
  ///
  /// In en, this message translates to:
  /// **'Platform console'**
  String get consoleTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navProperties.
  ///
  /// In en, this message translates to:
  /// **'Properties'**
  String get navProperties;

  /// No description provided for @navTenants.
  ///
  /// In en, this message translates to:
  /// **'Tenants'**
  String get navTenants;

  /// No description provided for @navMoney.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get navMoney;

  /// No description provided for @navPayments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get navPayments;

  /// No description provided for @navLease.
  ///
  /// In en, this message translates to:
  /// **'Lease'**
  String get navLease;

  /// No description provided for @navTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get navTasks;

  /// No description provided for @navBuildings.
  ///
  /// In en, this message translates to:
  /// **'Buildings'**
  String get navBuildings;

  /// No description provided for @navStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get navStaff;

  /// No description provided for @navReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get navReports;

  /// No description provided for @navOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get navOverview;

  /// The platform's own income (fees and subscriptions).
  ///
  /// In en, this message translates to:
  /// **'Earnings'**
  String get navEarnings;

  /// No description provided for @navErrors.
  ///
  /// In en, this message translates to:
  /// **'Errors'**
  String get navErrors;

  /// No description provided for @navPerformance.
  ///
  /// In en, this message translates to:
  /// **'Performance'**
  String get navPerformance;

  /// No description provided for @navAuditLog.
  ///
  /// In en, this message translates to:
  /// **'Audit log'**
  String get navAuditLog;

  /// No description provided for @navSupportSearch.
  ///
  /// In en, this message translates to:
  /// **'Support search'**
  String get navSupportSearch;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInTitle;

  /// No description provided for @signInIntro.
  ///
  /// In en, this message translates to:
  /// **'Enter your phone number. We\'ll send you a code to sign in or to create your account.'**
  String get signInIntro;

  /// No description provided for @signInIntroEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter your email. We\'ll send you a code to sign in or to create your account.'**
  String get signInIntroEmail;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneLabel;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @useEmailInstead.
  ///
  /// In en, this message translates to:
  /// **'Use email instead'**
  String get useEmailInstead;

  /// No description provided for @usePhoneInstead.
  ///
  /// In en, this message translates to:
  /// **'Use phone number instead'**
  String get usePhoneInstead;

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get sendCode;

  /// No description provided for @codeTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the code'**
  String get codeTitle;

  /// Where the one-time code was sent.
  ///
  /// In en, this message translates to:
  /// **'We sent a 6-digit code to {destination}.'**
  String codeSentTo(String destination);

  /// No description provided for @codeLabel.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get codeLabel;

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Send a new code'**
  String get resendCode;

  /// Countdown before a new code can be asked for.
  ///
  /// In en, this message translates to:
  /// **'New code in {time}'**
  String resendIn(String time);

  /// No description provided for @errorInvalidCode.
  ///
  /// In en, this message translates to:
  /// **'This code is wrong or has expired.'**
  String get errorInvalidCode;

  /// No description provided for @errorTooManyCodes.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Wait a little and try again.'**
  String get errorTooManyCodes;

  /// No description provided for @errorCountryNotSupported.
  ///
  /// In en, this message translates to:
  /// **'Codes can\'t be sent to this country yet. Use your email.'**
  String get errorCountryNotSupported;

  /// No description provided for @errorInvalidPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid mobile number, e.g. 0788 123 456.'**
  String get errorInvalidPhone;

  /// No description provided for @errorInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get errorInvalidEmail;

  /// No description provided for @errorSomethingWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get errorSomethingWrong;

  /// No description provided for @accountSuspended.
  ///
  /// In en, this message translates to:
  /// **'This account is suspended. Contact support.'**
  String get accountSuspended;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'Fill in this field.'**
  String get fieldRequired;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcomeTitle;

  /// No description provided for @yourNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get yourNameLabel;

  /// No description provided for @welcomeChoose.
  ///
  /// In en, this message translates to:
  /// **'How will you use the app?'**
  String get welcomeChoose;

  /// No description provided for @roleLandlordTitle.
  ///
  /// In en, this message translates to:
  /// **'I own or manage property'**
  String get roleLandlordTitle;

  /// No description provided for @roleLandlordText.
  ///
  /// In en, this message translates to:
  /// **'Manage buildings, tenants and rent. We review each landlord before the portal opens.'**
  String get roleLandlordText;

  /// No description provided for @roleTenantTitle.
  ///
  /// In en, this message translates to:
  /// **'I rent a place'**
  String get roleTenantTitle;

  /// No description provided for @roleTenantText.
  ///
  /// In en, this message translates to:
  /// **'Ask your landlord to accept you, then follow your rent and requests.'**
  String get roleTenantText;

  /// No description provided for @landlordRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Request landlord access'**
  String get landlordRequestTitle;

  /// No description provided for @organisationNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Business or property name'**
  String get organisationNameLabel;

  /// No description provided for @unitCountLabel.
  ///
  /// In en, this message translates to:
  /// **'About how many units?'**
  String get unitCountLabel;

  /// No description provided for @unitCountInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a number of 1 or more.'**
  String get unitCountInvalid;

  /// No description provided for @areaLabel.
  ///
  /// In en, this message translates to:
  /// **'Where are your properties?'**
  String get areaLabel;

  /// No description provided for @areaHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Kicukiro, Kigali'**
  String get areaHint;

  /// No description provided for @sendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get sendRequest;

  /// No description provided for @requestReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Your request is being reviewed'**
  String get requestReviewTitle;

  /// No description provided for @requestReviewText.
  ///
  /// In en, this message translates to:
  /// **'We check every landlord before opening the portal. Come back later or check again.'**
  String get requestReviewText;

  /// No description provided for @requestRejectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your request was not approved'**
  String get requestRejectedTitle;

  /// Why the platform team rejected a landlord request.
  ///
  /// In en, this message translates to:
  /// **'Reason: {reason}'**
  String requestRejectedReason(String reason);

  /// No description provided for @requestAgain.
  ///
  /// In en, this message translates to:
  /// **'Send a new request'**
  String get requestAgain;

  /// No description provided for @checkAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get checkAgain;

  /// No description provided for @tenantRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Join your landlord'**
  String get tenantRequestTitle;

  /// No description provided for @tenantRequestIntro.
  ///
  /// In en, this message translates to:
  /// **'Enter your landlord\'s phone number or email. Ask them for it if you don\'t have it.'**
  String get tenantRequestIntro;

  /// No description provided for @landlordContactLabel.
  ///
  /// In en, this message translates to:
  /// **'Landlord\'s phone or email'**
  String get landlordContactLabel;

  /// No description provided for @findLandlord.
  ///
  /// In en, this message translates to:
  /// **'Find landlord'**
  String get findLandlord;

  /// No description provided for @landlordNotFound.
  ///
  /// In en, this message translates to:
  /// **'No landlord uses this phone number or email yet. Ask them to join.'**
  String get landlordNotFound;

  /// No description provided for @chooseOrganisation.
  ///
  /// In en, this message translates to:
  /// **'Who do you rent from?'**
  String get chooseOrganisation;

  /// No description provided for @tenantMessageLabel.
  ///
  /// In en, this message translates to:
  /// **'Which place do you rent? (optional)'**
  String get tenantMessageLabel;

  /// No description provided for @tenantMessageHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Flat 3, second floor'**
  String get tenantMessageHint;

  /// No description provided for @alreadyAsked.
  ///
  /// In en, this message translates to:
  /// **'You already asked this landlord.'**
  String get alreadyAsked;

  /// No description provided for @myRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your requests'**
  String get myRequestsTitle;

  /// A tenant's request waiting for the landlord.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {name} to answer'**
  String tenantRequestWaiting(String name);

  /// A landlord declined the tenant's request.
  ///
  /// In en, this message translates to:
  /// **'{name} declined your request'**
  String tenantRequestDeclined(String name);

  /// No description provided for @withdrawRequest.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get withdrawRequest;

  /// No description provided for @switchRoleTitle.
  ///
  /// In en, this message translates to:
  /// **'Your roles'**
  String get switchRoleTitle;

  /// No description provided for @roleOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get roleOwner;

  /// No description provided for @roleManager.
  ///
  /// In en, this message translates to:
  /// **'Manager'**
  String get roleManager;

  /// No description provided for @roleStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get roleStaff;

  /// No description provided for @roleTenant.
  ///
  /// In en, this message translates to:
  /// **'Tenant'**
  String get roleTenant;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @notSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSet;

  /// No description provided for @devicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Signed-in devices'**
  String get devicesTitle;

  /// No description provided for @thisDevice.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get thisDevice;

  /// When a signed-in device last used the app.
  ///
  /// In en, this message translates to:
  /// **'Last active {date}'**
  String lastActive(String date);

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signOutUnsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Some changes aren\'t sent yet'**
  String get signOutUnsentTitle;

  /// Warning before signing out with changes not yet sent.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change is} other{{count} changes are}} still only on this phone. Wait for them to sync, or sign out now: they stay on this phone, hidden from other accounts, and are sent the next time you sign in here. Until then they are not encrypted.'**
  String signOutUnsentText(int count);

  /// No description provided for @waitForSync.
  ///
  /// In en, this message translates to:
  /// **'Wait'**
  String get waitForSync;

  /// No description provided for @signOutAnyway.
  ///
  /// In en, this message translates to:
  /// **'Sign out anyway'**
  String get signOutAnyway;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountText.
  ///
  /// In en, this message translates to:
  /// **'You will be signed out on every device. Your account is erased after 30 days; signing in again before then cancels it. Payment records stay, without your name.'**
  String get deleteAccountText;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteAccountConfirm;

  /// No description provided for @transferOwnershipFirst.
  ///
  /// In en, this message translates to:
  /// **'Give the owner role to someone else first.'**
  String get transferOwnershipFirst;

  /// No description provided for @contactInUse.
  ///
  /// In en, this message translates to:
  /// **'Another account already uses this.'**
  String get contactInUse;

  /// No description provided for @tenantRequestsIncomingTitle.
  ///
  /// In en, this message translates to:
  /// **'Requests to join'**
  String get tenantRequestsIncomingTitle;

  /// No description provided for @noTenantRequests.
  ///
  /// In en, this message translates to:
  /// **'No requests waiting'**
  String get noTenantRequests;

  /// No description provided for @noTenantRequestsText.
  ///
  /// In en, this message translates to:
  /// **'When someone who rents from you asks to join, their request appears here.'**
  String get noTenantRequestsText;

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @decline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get decline;

  /// No description provided for @alreadyMember.
  ///
  /// In en, this message translates to:
  /// **'You already belong to this organisation.'**
  String get alreadyMember;

  /// Shown with a live countdown after too many code requests or tries.
  ///
  /// In en, this message translates to:
  /// **'You can try again in {time}.'**
  String waitBeforeRetry(String time);

  /// No description provided for @addBuilding.
  ///
  /// In en, this message translates to:
  /// **'Add building'**
  String get addBuilding;

  /// No description provided for @editBuilding.
  ///
  /// In en, this message translates to:
  /// **'Edit building'**
  String get editBuilding;

  /// No description provided for @buildingName.
  ///
  /// In en, this message translates to:
  /// **'Building name'**
  String get buildingName;

  /// No description provided for @buildingNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Kimironko Heights'**
  String get buildingNameHint;

  /// No description provided for @buildingAddress.
  ///
  /// In en, this message translates to:
  /// **'Address or building name'**
  String get buildingAddress;

  /// No description provided for @buildingAddressHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. KG 7 Ave, or CHIC building'**
  String get buildingAddressHint;

  /// No description provided for @buildingLandmark.
  ///
  /// In en, this message translates to:
  /// **'Landmark (optional)'**
  String get buildingLandmark;

  /// No description provided for @buildingLandmarkHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Blue gate behind the market'**
  String get buildingLandmarkHint;

  /// No description provided for @locationNeeded.
  ///
  /// In en, this message translates to:
  /// **'Give an address or building name, or set the place on the map.'**
  String get locationNeeded;

  /// No description provided for @noBuildings.
  ///
  /// In en, this message translates to:
  /// **'No buildings yet'**
  String get noBuildings;

  /// No description provided for @noBuildingsText.
  ///
  /// In en, this message translates to:
  /// **'Add your first building, then its floors and units.'**
  String get noBuildingsText;

  /// No description provided for @noBuildingsStaffText.
  ///
  /// In en, this message translates to:
  /// **'Buildings added by the owner or a manager appear here.'**
  String get noBuildingsStaffText;

  /// How many units a building has.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No units} =1{1 unit} other{{count} units}}'**
  String unitCount(int count);

  /// No description provided for @showArchived.
  ///
  /// In en, this message translates to:
  /// **'Show archived'**
  String get showArchived;

  /// No description provided for @archived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get archived;

  /// No description provided for @archive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get archive;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @moreActions.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get moreActions;

  /// No description provided for @buildingGone.
  ///
  /// In en, this message translates to:
  /// **'This building is no longer here.'**
  String get buildingGone;

  /// No description provided for @unitGone.
  ///
  /// In en, this message translates to:
  /// **'This unit is no longer here.'**
  String get unitGone;

  /// No description provided for @archiveBuildingTitle.
  ///
  /// In en, this message translates to:
  /// **'Archive this building?'**
  String get archiveBuildingTitle;

  /// No description provided for @archiveUnitTitle.
  ///
  /// In en, this message translates to:
  /// **'Archive this unit?'**
  String get archiveUnitTitle;

  /// No description provided for @archiveText.
  ///
  /// In en, this message translates to:
  /// **'Hidden from lists, with its history kept. You can restore it at any time.'**
  String get archiveText;

  /// No description provided for @deleteBuildingTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this building?'**
  String get deleteBuildingTitle;

  /// Warning before deleting a building and its units.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{It is erased for everyone.} =1{It is erased for everyone, with its unit.} other{It is erased for everyone, with its {count} units.}} This cannot be undone.'**
  String deleteBuildingText(int count);

  /// No description provided for @deleteUnitTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this unit?'**
  String get deleteUnitTitle;

  /// No description provided for @deleteUnitText.
  ///
  /// In en, this message translates to:
  /// **'It is erased for everyone. This cannot be undone.'**
  String get deleteUnitText;

  /// No description provided for @locationTitle.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get locationTitle;

  /// No description provided for @setLocation.
  ///
  /// In en, this message translates to:
  /// **'Set on the map'**
  String get setLocation;

  /// No description provided for @noMapLocation.
  ///
  /// In en, this message translates to:
  /// **'Not on the map yet'**
  String get noMapLocation;

  /// No description provided for @openInGoogleMaps.
  ///
  /// In en, this message translates to:
  /// **'Open in Google Maps'**
  String get openInGoogleMaps;

  /// No description provided for @openMapsFailed.
  ///
  /// In en, this message translates to:
  /// **'No app could open the map.'**
  String get openMapsFailed;

  /// No description provided for @useMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my current location'**
  String get useMyLocation;

  /// No description provided for @locationTurnedOff.
  ///
  /// In en, this message translates to:
  /// **'Location is turned off on this phone.'**
  String get locationTurnedOff;

  /// No description provided for @locationDenied.
  ///
  /// In en, this message translates to:
  /// **'The app may not use your location.'**
  String get locationDenied;

  /// No description provided for @locationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Your location could not be found. Try outside, or paste the coordinates.'**
  String get locationUnavailable;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSettings;

  /// No description provided for @coordinatesHelp.
  ///
  /// In en, this message translates to:
  /// **'In Google Maps, touch and hold the place, then copy the numbers shown.'**
  String get coordinatesHelp;

  /// No description provided for @shortLinkNotSupported.
  ///
  /// In en, this message translates to:
  /// **'Short links don\'t contain the coordinates. Copy the numbers instead.'**
  String get shortLinkNotSupported;

  /// No description provided for @findPlace.
  ///
  /// In en, this message translates to:
  /// **'Find'**
  String get findPlace;

  /// No description provided for @findPlaceLabel.
  ///
  /// In en, this message translates to:
  /// **'Address, building name or coordinates'**
  String get findPlaceLabel;

  /// No description provided for @findPlaceHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. KG 7 Ave, CHIC building, or -1.944100, 30.061900'**
  String get findPlaceHint;

  /// No description provided for @findNoResults.
  ///
  /// In en, this message translates to:
  /// **'Nothing found. Try another name, or move the map.'**
  String get findNoResults;

  /// No description provided for @moveMapHint.
  ///
  /// In en, this message translates to:
  /// **'Move the map to put the pin on the place.'**
  String get moveMapHint;

  /// No description provided for @removeLocation.
  ///
  /// In en, this message translates to:
  /// **'Remove from the map'**
  String get removeLocation;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @mapLabel.
  ///
  /// In en, this message translates to:
  /// **'Map of the location'**
  String get mapLabel;

  /// No description provided for @floorsTitle.
  ///
  /// In en, this message translates to:
  /// **'Floors'**
  String get floorsTitle;

  /// No description provided for @addFloor.
  ///
  /// In en, this message translates to:
  /// **'Add floor'**
  String get addFloor;

  /// No description provided for @editFloor.
  ///
  /// In en, this message translates to:
  /// **'Edit floor'**
  String get editFloor;

  /// No description provided for @floorName.
  ///
  /// In en, this message translates to:
  /// **'Floor name'**
  String get floorName;

  /// No description provided for @floorNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Ground floor'**
  String get floorNameHint;

  /// No description provided for @floorLevel.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get floorLevel;

  /// No description provided for @floorLevelHelp.
  ///
  /// In en, this message translates to:
  /// **'0 for the ground floor, 1 for the first floor, -1 for a basement.'**
  String get floorLevelHelp;

  /// No description provided for @noFloors.
  ///
  /// In en, this message translates to:
  /// **'Floors are optional. Add them if your units are spread over several levels.'**
  String get noFloors;

  /// No description provided for @noFloor.
  ///
  /// In en, this message translates to:
  /// **'No floor'**
  String get noFloor;

  /// No description provided for @floorLabel.
  ///
  /// In en, this message translates to:
  /// **'Floor'**
  String get floorLabel;

  /// No description provided for @unitsTitle.
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get unitsTitle;

  /// No description provided for @addUnit.
  ///
  /// In en, this message translates to:
  /// **'Add unit'**
  String get addUnit;

  /// No description provided for @editUnit.
  ///
  /// In en, this message translates to:
  /// **'Edit unit'**
  String get editUnit;

  /// No description provided for @unitName.
  ///
  /// In en, this message translates to:
  /// **'Unit name or number'**
  String get unitName;

  /// No description provided for @unitNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. A3 or Shop 2'**
  String get unitNameHint;

  /// No description provided for @unitType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get unitType;

  /// No description provided for @noUnits.
  ///
  /// In en, this message translates to:
  /// **'No units yet. Add the flats, rooms, shops or spaces you let.'**
  String get noUnits;

  /// No description provided for @unitTypeApartment.
  ///
  /// In en, this message translates to:
  /// **'Apartment'**
  String get unitTypeApartment;

  /// No description provided for @unitTypeHouse.
  ///
  /// In en, this message translates to:
  /// **'House'**
  String get unitTypeHouse;

  /// No description provided for @unitTypeRoom.
  ///
  /// In en, this message translates to:
  /// **'Room'**
  String get unitTypeRoom;

  /// No description provided for @unitTypeOffice.
  ///
  /// In en, this message translates to:
  /// **'Office'**
  String get unitTypeOffice;

  /// No description provided for @unitTypeShop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get unitTypeShop;

  /// No description provided for @unitTypeMarketStall.
  ///
  /// In en, this message translates to:
  /// **'Market stall'**
  String get unitTypeMarketStall;

  /// No description provided for @unitTypeWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get unitTypeWarehouse;

  /// No description provided for @unitTypeParkingSpace.
  ///
  /// In en, this message translates to:
  /// **'Parking space'**
  String get unitTypeParkingSpace;

  /// No description provided for @categoryResidential.
  ///
  /// In en, this message translates to:
  /// **'Residential'**
  String get categoryResidential;

  /// No description provided for @categoryCommercial.
  ///
  /// In en, this message translates to:
  /// **'Commercial'**
  String get categoryCommercial;

  /// No description provided for @categoryEither.
  ///
  /// In en, this message translates to:
  /// **'Residential or commercial'**
  String get categoryEither;

  /// No description provided for @sizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Size (m²)'**
  String get sizeLabel;

  /// No description provided for @sizeRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the size: this type of unit is let by its size.'**
  String get sizeRequired;

  /// No description provided for @sizeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a size, e.g. 45 or 45.5.'**
  String get sizeInvalid;

  /// No description provided for @bedrooms.
  ///
  /// In en, this message translates to:
  /// **'Bedrooms'**
  String get bedrooms;

  /// No description provided for @bathrooms.
  ///
  /// In en, this message translates to:
  /// **'Bathrooms'**
  String get bathrooms;

  /// No description provided for @furnished.
  ///
  /// In en, this message translates to:
  /// **'Furnished'**
  String get furnished;

  /// No description provided for @privateBathroom.
  ///
  /// In en, this message translates to:
  /// **'Private bathroom'**
  String get privateBathroom;

  /// No description provided for @streetFacing.
  ///
  /// In en, this message translates to:
  /// **'Faces the street'**
  String get streetFacing;

  /// No description provided for @covered.
  ///
  /// In en, this message translates to:
  /// **'Covered'**
  String get covered;

  /// No description provided for @notesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get notesLabel;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @numberInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number.'**
  String get numberInvalid;

  /// No description provided for @photosTitle.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get photosTitle;

  /// No description provided for @photosOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional: add photos if you want, for example to show the place later.'**
  String get photosOptional;

  /// No description provided for @addPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get addPhoto;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get takePhoto;

  /// No description provided for @choosePhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose from the gallery'**
  String get choosePhoto;

  /// No description provided for @photoNeedsConnection.
  ///
  /// In en, this message translates to:
  /// **'Adding or removing photos needs a connection.'**
  String get photoNeedsConnection;

  /// No description provided for @photoUploading.
  ///
  /// In en, this message translates to:
  /// **'Sending the photo…'**
  String get photoUploading;

  /// No description provided for @deletePhotoTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this photo?'**
  String get deletePhotoTitle;

  /// A photo's place in the list, for screen readers.
  ///
  /// In en, this message translates to:
  /// **'Photo {number}'**
  String photoLabel(int number);

  /// No description provided for @photoUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Photo not available offline'**
  String get photoUnavailable;

  /// No description provided for @floorLevelTaken.
  ///
  /// In en, this message translates to:
  /// **'This building already has a floor at this level.'**
  String get floorLevelTaken;

  /// No description provided for @unitNameTaken.
  ///
  /// In en, this message translates to:
  /// **'This building already has a unit with this name.'**
  String get unitNameTaken;

  /// No description provided for @cannotBeUndone.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone.'**
  String get cannotBeUndone;

  /// No description provided for @unitCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get unitCategory;

  /// No description provided for @unitDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get unitDetailsTitle;

  /// No description provided for @deleteFloorTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this floor?'**
  String get deleteFloorTitle;

  /// No description provided for @deleteFloorText.
  ///
  /// In en, this message translates to:
  /// **'Its units stay in the building, without a floor.'**
  String get deleteFloorText;

  /// No description provided for @needsAttention.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get needsAttention;

  /// Reminder: a lease ends soon.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Lease ends tomorrow, on {date}} other{Lease ends in {days} days, on {date}}}'**
  String reminderEndsIn(int days, String date);

  /// No description provided for @reminderEndsToday.
  ///
  /// In en, this message translates to:
  /// **'Lease ends today'**
  String get reminderEndsToday;

  /// Reminder: a lease is still open after its end date.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{The end date passed yesterday ({date}): end or change the lease.} other{The end date passed {days} days ago ({date}): end or change the lease.}}'**
  String reminderEnded(int days, String date);

  /// Reminder: the last day either side can give notice before the end date.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Last day to give notice is tomorrow, {date}} other{Last day to give notice in {days} days, on {date}}}'**
  String reminderNoticeIn(int days, String date);

  /// No description provided for @reminderNoticeToday.
  ///
  /// In en, this message translates to:
  /// **'Today is the last day to give notice'**
  String get reminderNoticeToday;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all ({count})'**
  String seeAll(int count);

  /// No description provided for @noTenants.
  ///
  /// In en, this message translates to:
  /// **'No tenants yet'**
  String get noTenants;

  /// No description provided for @noTenantsText.
  ///
  /// In en, this message translates to:
  /// **'Add the people who rent from you. They don\'t need the app; you can invite them to it later.'**
  String get noTenantsText;

  /// No description provided for @addTenant.
  ///
  /// In en, this message translates to:
  /// **'Add tenant'**
  String get addTenant;

  /// No description provided for @editTenant.
  ///
  /// In en, this message translates to:
  /// **'Edit tenant'**
  String get editTenant;

  /// No description provided for @tenantName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get tenantName;

  /// No description provided for @tenantPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone number (optional)'**
  String get tenantPhone;

  /// No description provided for @tenantEmail.
  ///
  /// In en, this message translates to:
  /// **'Email (optional)'**
  String get tenantEmail;

  /// No description provided for @tenantContactHelp.
  ///
  /// In en, this message translates to:
  /// **'With a phone number or email, they can join the app later.'**
  String get tenantContactHelp;

  /// No description provided for @tenantContactInUse.
  ///
  /// In en, this message translates to:
  /// **'Another tenant already has this.'**
  String get tenantContactInUse;

  /// No description provided for @noActiveLease.
  ///
  /// In en, this message translates to:
  /// **'No active lease'**
  String get noActiveLease;

  /// No description provided for @usesTheApp.
  ///
  /// In en, this message translates to:
  /// **'Uses the app'**
  String get usesTheApp;

  /// No description provided for @notInTheApp.
  ///
  /// In en, this message translates to:
  /// **'Not in the app yet'**
  String get notInTheApp;

  /// No description provided for @tenantGone.
  ///
  /// In en, this message translates to:
  /// **'This tenant is no longer here.'**
  String get tenantGone;

  /// No description provided for @contactTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contactTitle;

  /// No description provided for @leasesTitle.
  ///
  /// In en, this message translates to:
  /// **'Leases'**
  String get leasesTitle;

  /// No description provided for @noLeases.
  ///
  /// In en, this message translates to:
  /// **'No lease yet.'**
  String get noLeases;

  /// No description provided for @leaseActiveSince.
  ///
  /// In en, this message translates to:
  /// **'Since {date}'**
  String leaseActiveSince(String date);

  /// The dates of a lease that has ended.
  ///
  /// In en, this message translates to:
  /// **'{start} to {end}'**
  String leaseEndedOn(String start, String end);

  /// No description provided for @archiveTenantTitle.
  ///
  /// In en, this message translates to:
  /// **'Archive this tenant?'**
  String get archiveTenantTitle;

  /// No description provided for @deleteTenantTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this tenant?'**
  String get deleteTenantTitle;

  /// No description provided for @deleteTenantText.
  ///
  /// In en, this message translates to:
  /// **'They are erased for everyone. This cannot be undone.'**
  String get deleteTenantText;

  /// No description provided for @inviteToApp.
  ///
  /// In en, this message translates to:
  /// **'Invite to the app'**
  String get inviteToApp;

  /// No description provided for @inviteTitle.
  ///
  /// In en, this message translates to:
  /// **'Invite {name} to the app'**
  String inviteTitle(String name);

  /// No description provided for @inviteValidUntil.
  ///
  /// In en, this message translates to:
  /// **'Works once, until {date}.'**
  String inviteValidUntil(String date);

  /// How a tenant uses an invitation code; choice is the button they tap.
  ///
  /// In en, this message translates to:
  /// **'Give them this code. In the app, they choose “{choice}” and type it. A new code replaces this one.'**
  String inviteHowTo(String choice);

  /// No description provided for @copyCode.
  ///
  /// In en, this message translates to:
  /// **'Copy the code'**
  String get copyCode;

  /// No description provided for @codeCopied.
  ///
  /// In en, this message translates to:
  /// **'Code copied'**
  String get codeCopied;

  /// No description provided for @sameContact.
  ///
  /// In en, this message translates to:
  /// **'Same phone or email'**
  String get sameContact;

  /// No description provided for @linkRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Who is {name}?'**
  String linkRequestTitle(String name);

  /// No description provided for @linkRequestText.
  ///
  /// In en, this message translates to:
  /// **'If you already added them as a tenant, choose their record so their leases show in their app.'**
  String get linkRequestText;

  /// No description provided for @newTenantRecord.
  ///
  /// In en, this message translates to:
  /// **'A new tenant'**
  String get newTenantRecord;

  /// No description provided for @unitTenancyTitle.
  ///
  /// In en, this message translates to:
  /// **'Tenant'**
  String get unitTenancyTitle;

  /// No description provided for @addLease.
  ///
  /// In en, this message translates to:
  /// **'Add lease'**
  String get addLease;

  /// No description provided for @editLease.
  ///
  /// In en, this message translates to:
  /// **'Edit lease'**
  String get editLease;

  /// No description provided for @leaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Lease'**
  String get leaseTitle;

  /// No description provided for @leaseGone.
  ///
  /// In en, this message translates to:
  /// **'This lease is no longer here.'**
  String get leaseGone;

  /// No description provided for @leaseUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get leaseUnit;

  /// No description provided for @leaseTenant.
  ///
  /// In en, this message translates to:
  /// **'Tenant'**
  String get leaseTenant;

  /// No description provided for @leaseStart.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get leaseStart;

  /// No description provided for @leaseEnd.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get leaseEnd;

  /// No description provided for @leaseEndOptional.
  ///
  /// In en, this message translates to:
  /// **'End date (optional)'**
  String get leaseEndOptional;

  /// No description provided for @leaseNoEnd.
  ///
  /// In en, this message translates to:
  /// **'No end date'**
  String get leaseNoEnd;

  /// No description provided for @leaseRent.
  ///
  /// In en, this message translates to:
  /// **'Rent'**
  String get leaseRent;

  /// No description provided for @leasePeriod.
  ///
  /// In en, this message translates to:
  /// **'Rent paid'**
  String get leasePeriod;

  /// No description provided for @rentPeriodMonthly.
  ///
  /// In en, this message translates to:
  /// **'Every month'**
  String get rentPeriodMonthly;

  /// No description provided for @rentPeriodQuarterly.
  ///
  /// In en, this message translates to:
  /// **'Every 3 months'**
  String get rentPeriodQuarterly;

  /// No description provided for @rentPeriodHalfYearly.
  ///
  /// In en, this message translates to:
  /// **'Every 6 months'**
  String get rentPeriodHalfYearly;

  /// No description provided for @rentPeriodYearly.
  ///
  /// In en, this message translates to:
  /// **'Every year'**
  String get rentPeriodYearly;

  /// No description provided for @leaseDueDay.
  ///
  /// In en, this message translates to:
  /// **'Rent due day'**
  String get leaseDueDay;

  /// The day of the month rent is due.
  ///
  /// In en, this message translates to:
  /// **'Day {day}'**
  String dueDayValue(int day);

  /// No description provided for @dueDayHelp.
  ///
  /// In en, this message translates to:
  /// **'Up to the 28th, so the day exists in every month.'**
  String get dueDayHelp;

  /// No description provided for @leaseDeposit.
  ///
  /// In en, this message translates to:
  /// **'Deposit'**
  String get leaseDeposit;

  /// No description provided for @leaseDepositOptional.
  ///
  /// In en, this message translates to:
  /// **'Deposit (optional)'**
  String get leaseDepositOptional;

  /// No description provided for @leaseNoDeposit.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get leaseNoDeposit;

  /// No description provided for @leaseNotice.
  ///
  /// In en, this message translates to:
  /// **'Notice'**
  String get leaseNotice;

  /// No description provided for @leaseNoticeOptional.
  ///
  /// In en, this message translates to:
  /// **'Notice in days (optional)'**
  String get leaseNoticeOptional;

  /// No description provided for @noticeHelp.
  ///
  /// In en, this message translates to:
  /// **'How long before leaving either side must say so. Reminders use it.'**
  String get noticeHelp;

  /// No description provided for @noticeDaysValue.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day} other{{days} days}}'**
  String noticeDaysValue(int days);

  /// No description provided for @amountInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount above zero, e.g. 150000.'**
  String get amountInvalid;

  /// No description provided for @leaseStartNeeded.
  ///
  /// In en, this message translates to:
  /// **'Enter the start date.'**
  String get leaseStartNeeded;

  /// No description provided for @leaseEndAfterStart.
  ///
  /// In en, this message translates to:
  /// **'The end date must be after the start date.'**
  String get leaseEndAfterStart;

  /// No description provided for @noFreeUnits.
  ///
  /// In en, this message translates to:
  /// **'No free unit. Add a unit or end a lease first.'**
  String get noFreeUnits;

  /// No description provided for @noTenantsToChoose.
  ///
  /// In en, this message translates to:
  /// **'No tenant yet. Add one first.'**
  String get noTenantsToChoose;

  /// No description provided for @changeAsksConfirmation.
  ///
  /// In en, this message translates to:
  /// **'The tenant confirmed this lease. Changing a date or an amount asks them to confirm it again.'**
  String get changeAsksConfirmation;

  /// No description provided for @readFromDocument.
  ///
  /// In en, this message translates to:
  /// **'Read from a document'**
  String get readFromDocument;

  /// No description provided for @readingLease.
  ///
  /// In en, this message translates to:
  /// **'Reading the document…'**
  String get readingLease;

  /// No description provided for @readFromDocumentHelp.
  ///
  /// In en, this message translates to:
  /// **'The phone reads a PDF or photos of the lease, without the internet, and suggests what it finds.'**
  String get readFromDocumentHelp;

  /// No description provided for @choosePdf.
  ///
  /// In en, this message translates to:
  /// **'Choose a PDF'**
  String get choosePdf;

  /// No description provided for @choosePhotos.
  ///
  /// In en, this message translates to:
  /// **'Choose photos from the gallery'**
  String get choosePhotos;

  /// No description provided for @foundInLeaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Found in the lease'**
  String get foundInLeaseTitle;

  /// No description provided for @foundInLeaseText.
  ///
  /// In en, this message translates to:
  /// **'Check each value against the lease. Untick what is wrong; you can still change everything afterwards.'**
  String get foundInLeaseText;

  /// No description provided for @useTheseValues.
  ///
  /// In en, this message translates to:
  /// **'Use these values'**
  String get useTheseValues;

  /// No description provided for @nothingFoundInLease.
  ///
  /// In en, this message translates to:
  /// **'No terms were found in this document. Fill them in yourself.'**
  String get nothingFoundInLease;

  /// No description provided for @leaseReadFailed.
  ///
  /// In en, this message translates to:
  /// **'The document could not be read. Fill in the terms yourself.'**
  String get leaseReadFailed;

  /// No description provided for @leaseActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get leaseActive;

  /// No description provided for @leaseEndedBadge.
  ///
  /// In en, this message translates to:
  /// **'Ended on {date}'**
  String leaseEndedBadge(String date);

  /// No description provided for @confirmedByTenant.
  ///
  /// In en, this message translates to:
  /// **'Confirmed by the tenant'**
  String get confirmedByTenant;

  /// No description provided for @notConfirmedYet.
  ///
  /// In en, this message translates to:
  /// **'Not confirmed by the tenant yet'**
  String get notConfirmedYet;

  /// No description provided for @leaseTermsTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get leaseTermsTitle;

  /// No description provided for @endLease.
  ///
  /// In en, this message translates to:
  /// **'End lease'**
  String get endLease;

  /// No description provided for @endLeaseOn.
  ///
  /// In en, this message translates to:
  /// **'Last day of the lease'**
  String get endLeaseOn;

  /// No description provided for @endLeaseTitle.
  ///
  /// In en, this message translates to:
  /// **'End this lease?'**
  String get endLeaseTitle;

  /// No description provided for @endLeaseText.
  ///
  /// In en, this message translates to:
  /// **'The lease ends on {date}. It stays in the tenant\'s history, and the unit becomes free.'**
  String endLeaseText(String date);

  /// No description provided for @deleteLeaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this lease?'**
  String get deleteLeaseTitle;

  /// No description provided for @leaseHasEnded.
  ///
  /// In en, this message translates to:
  /// **'This lease has ended.'**
  String get leaseHasEnded;

  /// No description provided for @depositTitle.
  ///
  /// In en, this message translates to:
  /// **'Deposit'**
  String get depositTitle;

  /// No description provided for @depositHeld.
  ///
  /// In en, this message translates to:
  /// **'Held now'**
  String get depositHeld;

  /// No description provided for @depositHeldNow.
  ///
  /// In en, this message translates to:
  /// **'Held now: {amount}'**
  String depositHeldNow(String amount);

  /// No description provided for @recordDeposit.
  ///
  /// In en, this message translates to:
  /// **'Record deposit'**
  String get recordDeposit;

  /// No description provided for @depositKind.
  ///
  /// In en, this message translates to:
  /// **'What happened'**
  String get depositKind;

  /// No description provided for @depositReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get depositReceived;

  /// No description provided for @depositDeduction.
  ///
  /// In en, this message translates to:
  /// **'Kept (deduction)'**
  String get depositDeduction;

  /// No description provided for @depositRefund.
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get depositRefund;

  /// No description provided for @depositAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get depositAmount;

  /// No description provided for @depositDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get depositDate;

  /// No description provided for @depositReason.
  ///
  /// In en, this message translates to:
  /// **'Why it is kept'**
  String get depositReason;

  /// No description provided for @depositReasonOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get depositReasonOptional;

  /// No description provided for @depositReasonNeeded.
  ///
  /// In en, this message translates to:
  /// **'Say why this amount is kept.'**
  String get depositReasonNeeded;

  /// No description provided for @depositReversal.
  ///
  /// In en, this message translates to:
  /// **'Reversal'**
  String get depositReversal;

  /// No description provided for @depositReverse.
  ///
  /// In en, this message translates to:
  /// **'Reverse'**
  String get depositReverse;

  /// No description provided for @depositReverseTitle.
  ///
  /// In en, this message translates to:
  /// **'Reverse this entry?'**
  String get depositReverseTitle;

  /// No description provided for @depositReverseText.
  ///
  /// In en, this message translates to:
  /// **'This records a reversal of {amount}, dated today. The entry stays, marked as reversed. After 7 days, only the platform team can reverse an entry.'**
  String depositReverseText(String amount);

  /// No description provided for @depositReverseReason.
  ///
  /// In en, this message translates to:
  /// **'Why it is reversed'**
  String get depositReverseReason;

  /// No description provided for @depositReverseReasonNeeded.
  ///
  /// In en, this message translates to:
  /// **'Say why this entry is reversed.'**
  String get depositReverseReasonNeeded;

  /// No description provided for @depositReversed.
  ///
  /// In en, this message translates to:
  /// **'Reversed'**
  String get depositReversed;

  /// No description provided for @depositReversedOn.
  ///
  /// In en, this message translates to:
  /// **'Reversed on {date}: {reason}'**
  String depositReversedOn(String date, String reason);

  /// No description provided for @depositReverseAskPlatform.
  ///
  /// In en, this message translates to:
  /// **'To reverse it now, ask the platform team.'**
  String get depositReverseAskPlatform;

  /// No description provided for @moreThanHeld.
  ///
  /// In en, this message translates to:
  /// **'This is more than the deposit held.'**
  String get moreThanHeld;

  /// No description provided for @documentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get documentsTitle;

  /// No description provided for @noDocument.
  ///
  /// In en, this message translates to:
  /// **'No document attached'**
  String get noDocument;

  /// No description provided for @addDocument.
  ///
  /// In en, this message translates to:
  /// **'Add document'**
  String get addDocument;

  /// No description provided for @documentPdf.
  ///
  /// In en, this message translates to:
  /// **'Lease (PDF)'**
  String get documentPdf;

  /// No description provided for @documentPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo {number}'**
  String documentPhoto(int number);

  /// No description provided for @documentPages.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 page} other{{count} pages}}'**
  String documentPages(int count);

  /// No description provided for @documentNeedsConnection.
  ///
  /// In en, this message translates to:
  /// **'Adding or removing documents needs a connection.'**
  String get documentNeedsConnection;

  /// No description provided for @deleteDocumentTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this document?'**
  String get deleteDocumentTitle;

  /// No description provided for @documentInvalid.
  ///
  /// In en, this message translates to:
  /// **'This file cannot be added. Send a plain PDF, or a JPEG, PNG or WebP photo.'**
  String get documentInvalid;

  /// No description provided for @documentTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This PDF is too large: up to 15 MB and 30 pages.'**
  String get documentTooLarge;

  /// No description provided for @pdfEncrypted.
  ///
  /// In en, this message translates to:
  /// **'Send the PDF without its password.'**
  String get pdfEncrypted;

  /// No description provided for @tooManyDocuments.
  ///
  /// In en, this message translates to:
  /// **'A lease can have at most 20 documents.'**
  String get tooManyDocuments;

  /// No description provided for @notSyncedYet.
  ///
  /// In en, this message translates to:
  /// **'This is not on the server yet. Wait for the phone to sync, then try again.'**
  String get notSyncedYet;

  /// No description provided for @tenantAlreadyLinked.
  ///
  /// In en, this message translates to:
  /// **'This tenant already uses the app.'**
  String get tenantAlreadyLinked;

  /// No description provided for @alreadyTenant.
  ///
  /// In en, this message translates to:
  /// **'This person is already a tenant of this landlord.'**
  String get alreadyTenant;

  /// No description provided for @tenantContactTaken.
  ///
  /// In en, this message translates to:
  /// **'One of your tenant records already has this person\'s phone or email. Choose that record instead.'**
  String get tenantContactTaken;

  /// No description provided for @invitationCodeChoice.
  ///
  /// In en, this message translates to:
  /// **'I have an invitation code'**
  String get invitationCodeChoice;

  /// No description provided for @invitationCodeChoiceText.
  ///
  /// In en, this message translates to:
  /// **'Your landlord gave you a code: join them straight away.'**
  String get invitationCodeChoiceText;

  /// No description provided for @invitationCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Join with a code'**
  String get invitationCodeTitle;

  /// No description provided for @invitationCodeIntro.
  ///
  /// In en, this message translates to:
  /// **'Type the code your landlord gave you. It works once, for 7 days.'**
  String get invitationCodeIntro;

  /// No description provided for @invitationCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Invitation code'**
  String get invitationCodeLabel;

  /// No description provided for @invitationCodeLength.
  ///
  /// In en, this message translates to:
  /// **'The code has 8 letters and digits.'**
  String get invitationCodeLength;

  /// No description provided for @joinLandlord.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get joinLandlord;

  /// No description provided for @invitationInvalid.
  ///
  /// In en, this message translates to:
  /// **'This code does not work. Check it, or ask your landlord for a new one.'**
  String get invitationInvalid;

  /// No description provided for @invitationTooManyTries.
  ///
  /// In en, this message translates to:
  /// **'Too many wrong codes. Try again in an hour.'**
  String get invitationTooManyTries;

  /// No description provided for @noLeaseYet.
  ///
  /// In en, this message translates to:
  /// **'No lease yet'**
  String get noLeaseYet;

  /// No description provided for @noLeaseYetText.
  ///
  /// In en, this message translates to:
  /// **'When your landlord adds your lease, you can read and confirm it here.'**
  String get noLeaseYetText;

  /// No description provided for @youConfirmed.
  ///
  /// In en, this message translates to:
  /// **'You confirmed this lease'**
  String get youConfirmed;

  /// No description provided for @pleaseConfirm.
  ///
  /// In en, this message translates to:
  /// **'Please read and confirm'**
  String get pleaseConfirm;

  /// No description provided for @confirmLease.
  ///
  /// In en, this message translates to:
  /// **'Confirm the lease'**
  String get confirmLease;

  /// No description provided for @confirmLeaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm this lease?'**
  String get confirmLeaseTitle;

  /// No description provided for @confirmLeaseText.
  ///
  /// In en, this message translates to:
  /// **'You confirm that these terms and documents are the ones you agreed with {landlord}.'**
  String confirmLeaseText(String landlord);

  /// No description provided for @placeTitle.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get placeTitle;

  /// No description provided for @landlord.
  ///
  /// In en, this message translates to:
  /// **'Landlord'**
  String get landlord;

  /// No description provided for @landmark.
  ///
  /// In en, this message translates to:
  /// **'Landmark'**
  String get landmark;

  /// No description provided for @chargeRent.
  ///
  /// In en, this message translates to:
  /// **'Rent'**
  String get chargeRent;

  /// No description provided for @chargeServiceCharge.
  ///
  /// In en, this message translates to:
  /// **'Service charge'**
  String get chargeServiceCharge;

  /// No description provided for @chargeUtilities.
  ///
  /// In en, this message translates to:
  /// **'Utilities'**
  String get chargeUtilities;

  /// No description provided for @chargeLateFee.
  ///
  /// In en, this message translates to:
  /// **'Late fee'**
  String get chargeLateFee;

  /// No description provided for @chargeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get chargeOther;

  /// No description provided for @chargeOpeningBalance.
  ///
  /// In en, this message translates to:
  /// **'Owed before'**
  String get chargeOpeningBalance;

  /// No description provided for @chargeCredit.
  ///
  /// In en, this message translates to:
  /// **'Days given back'**
  String get chargeCredit;

  /// No description provided for @paymentCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get paymentCash;

  /// No description provided for @paymentBank.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get paymentBank;

  /// No description provided for @paymentMobileMoney.
  ///
  /// In en, this message translates to:
  /// **'Mobile money'**
  String get paymentMobileMoney;

  /// No description provided for @reversedBadge.
  ///
  /// In en, this message translates to:
  /// **'Reversed'**
  String get reversedBadge;

  /// No description provided for @unpaidBadge.
  ///
  /// In en, this message translates to:
  /// **'Unpaid'**
  String get unpaidBadge;

  /// No description provided for @reverseInvoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Reverse this charge?'**
  String get reverseInvoiceTitle;

  /// No description provided for @reversePaymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Reverse this payment?'**
  String get reversePaymentTitle;

  /// No description provided for @billingReverseText.
  ///
  /// In en, this message translates to:
  /// **'This records a reversal of {amount}, dated today. The record stays, marked as reversed. After 7 days, only the platform team can reverse it.'**
  String billingReverseText(String amount);

  /// No description provided for @billingReverseReasonNeeded.
  ///
  /// In en, this message translates to:
  /// **'Say why this is reversed.'**
  String get billingReverseReasonNeeded;

  /// No description provided for @recordPayment.
  ///
  /// In en, this message translates to:
  /// **'Record payment'**
  String get recordPayment;

  /// No description provided for @paymentAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount paid'**
  String get paymentAmount;

  /// No description provided for @stillOwedNow.
  ///
  /// In en, this message translates to:
  /// **'Still owed now: {amount}'**
  String stillOwedNow(String amount);

  /// No description provided for @paidOn.
  ///
  /// In en, this message translates to:
  /// **'Paid on'**
  String get paidOn;

  /// No description provided for @paidOnFuture.
  ///
  /// In en, this message translates to:
  /// **'This date has not come yet.'**
  String get paidOnFuture;

  /// No description provided for @paidBy.
  ///
  /// In en, this message translates to:
  /// **'Paid by'**
  String get paidBy;

  /// No description provided for @paymentMethodNeeded.
  ///
  /// In en, this message translates to:
  /// **'Choose how it was paid.'**
  String get paymentMethodNeeded;

  /// No description provided for @paymentReferenceOptional.
  ///
  /// In en, this message translates to:
  /// **'Reference (optional)'**
  String get paymentReferenceOptional;

  /// No description provided for @paymentReferenceHelp.
  ///
  /// In en, this message translates to:
  /// **'For example the mobile money transaction ID or the bank reference.'**
  String get paymentReferenceHelp;

  /// No description provided for @noteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get noteOptional;

  /// No description provided for @leaseEndedShort.
  ///
  /// In en, this message translates to:
  /// **'ended'**
  String get leaseEndedShort;

  /// No description provided for @addCharge.
  ///
  /// In en, this message translates to:
  /// **'Add charge'**
  String get addCharge;

  /// No description provided for @chargeKind.
  ///
  /// In en, this message translates to:
  /// **'What it is for'**
  String get chargeKind;

  /// No description provided for @openingBalanceHelp.
  ///
  /// In en, this message translates to:
  /// **'What the tenant already owed before you started using the app. It is not counted as this year\'s income.'**
  String get openingBalanceHelp;

  /// No description provided for @chargeAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get chargeAmount;

  /// No description provided for @chargeDueDate.
  ///
  /// In en, this message translates to:
  /// **'Due on'**
  String get chargeDueDate;

  /// No description provided for @chargeNote.
  ///
  /// In en, this message translates to:
  /// **'What it is'**
  String get chargeNote;

  /// No description provided for @chargeNoteNeeded.
  ///
  /// In en, this message translates to:
  /// **'Say what this charge is for.'**
  String get chargeNoteNeeded;

  /// No description provided for @paymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get paymentTitle;

  /// No description provided for @paymentGone.
  ///
  /// In en, this message translates to:
  /// **'This payment is no longer here'**
  String get paymentGone;

  /// No description provided for @receiptAfterSync.
  ///
  /// In en, this message translates to:
  /// **'Receipt after sync'**
  String get receiptAfterSync;

  /// No description provided for @receiptTitle.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get receiptTitle;

  /// No description provided for @receiptNumber.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get receiptNumber;

  /// No description provided for @numberAfterSync.
  ///
  /// In en, this message translates to:
  /// **'Number after sync'**
  String get numberAfterSync;

  /// No description provided for @receivedFrom.
  ///
  /// In en, this message translates to:
  /// **'Received from'**
  String get receivedFrom;

  /// No description provided for @paymentReference.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get paymentReference;

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get note;

  /// No description provided for @openReceipt.
  ///
  /// In en, this message translates to:
  /// **'Open the receipt'**
  String get openReceipt;

  /// No description provided for @shareReceipt.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareReceipt;

  /// No description provided for @creditAfterPayment.
  ///
  /// In en, this message translates to:
  /// **'Credit after this payment'**
  String get creditAfterPayment;

  /// No description provided for @owedAfterPayment.
  ///
  /// In en, this message translates to:
  /// **'Still owed after this payment'**
  String get owedAfterPayment;

  /// No description provided for @billingNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Rent is charged once this lease reaches the server.'**
  String get billingNotStarted;

  /// No description provided for @billingStartsOn.
  ///
  /// In en, this message translates to:
  /// **'Rent is charged from {date}, ahead of each due day.'**
  String billingStartsOn(String date);

  /// No description provided for @chargesTitle.
  ///
  /// In en, this message translates to:
  /// **'Charges'**
  String get chargesTitle;

  /// No description provided for @paymentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get paymentsTitle;

  /// No description provided for @showAll.
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get showAll;

  /// No description provided for @lateSince.
  ///
  /// In en, this message translates to:
  /// **'Late since {date}'**
  String lateSince(String date);

  /// No description provided for @tenantCredit.
  ///
  /// In en, this message translates to:
  /// **'Paid in advance'**
  String get tenantCredit;

  /// No description provided for @stillOwed.
  ///
  /// In en, this message translates to:
  /// **'Still owed'**
  String get stillOwed;

  /// No description provided for @dueOn.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String dueOn(String date);

  /// No description provided for @paidOnDay.
  ///
  /// In en, this message translates to:
  /// **'Paid {date}'**
  String paidOnDay(String date);

  /// No description provided for @lateFee.
  ///
  /// In en, this message translates to:
  /// **'Late fee'**
  String get lateFee;

  /// No description provided for @lateFeeHelp.
  ///
  /// In en, this message translates to:
  /// **'Only if your lease sets one. It is added once to each charge still unpaid after the grace days.'**
  String get lateFeeHelp;

  /// No description provided for @lateFeeNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get lateFeeNone;

  /// No description provided for @lateFeeFixed.
  ///
  /// In en, this message translates to:
  /// **'A fixed amount'**
  String get lateFeeFixed;

  /// No description provided for @lateFeePercent.
  ///
  /// In en, this message translates to:
  /// **'A percentage of what is unpaid'**
  String get lateFeePercent;

  /// No description provided for @lateFeeAmount.
  ///
  /// In en, this message translates to:
  /// **'Late fee amount'**
  String get lateFeeAmount;

  /// No description provided for @lateFeePercentOfUnpaid.
  ///
  /// In en, this message translates to:
  /// **'Percentage of what is unpaid'**
  String get lateFeePercentOfUnpaid;

  /// No description provided for @lateFeePercentInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a percentage above 0, up to 100.'**
  String get lateFeePercentInvalid;

  /// No description provided for @lateFeeGraceDays.
  ///
  /// In en, this message translates to:
  /// **'Grace days'**
  String get lateFeeGraceDays;

  /// No description provided for @lateFeeGraceHelp.
  ///
  /// In en, this message translates to:
  /// **'Days after the due day before the fee is added.'**
  String get lateFeeGraceHelp;

  /// No description provided for @percentOfUnpaid.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of what is unpaid'**
  String percentOfUnpaid(String percent);

  /// No description provided for @lateFeeValue.
  ///
  /// In en, this message translates to:
  /// **'{fee} after {days, plural, =1{1 day} other{{days} days}}'**
  String lateFeeValue(String fee, int days);

  /// No description provided for @billingTitle.
  ///
  /// In en, this message translates to:
  /// **'Rent and payments'**
  String get billingTitle;

  /// No description provided for @moneySummary.
  ///
  /// In en, this message translates to:
  /// **'In all'**
  String get moneySummary;

  /// No description provided for @arrearsTitle.
  ///
  /// In en, this message translates to:
  /// **'Who is late'**
  String get arrearsTitle;

  /// No description provided for @arrearsDetail.
  ///
  /// In en, this message translates to:
  /// **'{amount} late for {days, plural, =1{1 day} other{{days} days}}'**
  String arrearsDetail(String amount, int days);

  /// No description provided for @recentPayments.
  ///
  /// In en, this message translates to:
  /// **'Recent payments'**
  String get recentPayments;

  /// No description provided for @noPaymentsYet.
  ///
  /// In en, this message translates to:
  /// **'No payments yet'**
  String get noPaymentsYet;

  /// No description provided for @noPaymentsYetText.
  ///
  /// In en, this message translates to:
  /// **'Payments you record, in cash, by bank or by mobile money, appear here with their receipts.'**
  String get noPaymentsYetText;

  /// No description provided for @lateInAll.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get lateInAll;

  /// No description provided for @owedInAll.
  ///
  /// In en, this message translates to:
  /// **'Still owed'**
  String get owedInAll;

  /// No description provided for @billingShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get billingShow;

  /// No description provided for @billingUnpaid.
  ///
  /// In en, this message translates to:
  /// **'Unpaid ({count})'**
  String billingUnpaid(int count);

  /// No description provided for @billingPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid ({count})'**
  String billingPaid(int count);

  /// No description provided for @billingNothingUnpaid.
  ///
  /// In en, this message translates to:
  /// **'Nothing left to pay.'**
  String get billingNothingUnpaid;

  /// No description provided for @tenantNothingBilled.
  ///
  /// In en, this message translates to:
  /// **'Your landlord has not charged anything yet.'**
  String get tenantNothingBilled;

  /// No description provided for @leaseFrom.
  ///
  /// In en, this message translates to:
  /// **'From {date}'**
  String leaseFrom(String date);

  /// No description provided for @nextCharge.
  ///
  /// In en, this message translates to:
  /// **'Next charge, due {date}'**
  String nextCharge(String date);

  /// No description provided for @seePayments.
  ///
  /// In en, this message translates to:
  /// **'See payments'**
  String get seePayments;

  /// No description provided for @seeLease.
  ///
  /// In en, this message translates to:
  /// **'See the lease'**
  String get seeLease;

  /// No description provided for @importTenants.
  ///
  /// In en, this message translates to:
  /// **'Import tenants'**
  String get importTenants;

  /// No description provided for @importIntro.
  ///
  /// In en, this message translates to:
  /// **'Bring in the tenants you already have, with their units, leases, deposits and what they still owe. Nothing is saved until you check the rows and import them. Up to {max} rows at a time.'**
  String importIntro(int max);

  /// No description provided for @importFromFile.
  ///
  /// In en, this message translates to:
  /// **'A spreadsheet (CSV or Excel)'**
  String get importFromFile;

  /// No description provided for @importFromFileText.
  ///
  /// In en, this message translates to:
  /// **'Save an older .xls file as .xlsx or CSV first.'**
  String get importFromFileText;

  /// No description provided for @importFromCamera.
  ///
  /// In en, this message translates to:
  /// **'Take photos of a register'**
  String get importFromCamera;

  /// No description provided for @importFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose photos of a register'**
  String get importFromGallery;

  /// No description provided for @importPhotosText.
  ///
  /// In en, this message translates to:
  /// **'Printed registers read best. Handwriting often reads poorly: you then type what the phone could not read.'**
  String get importPhotosText;

  /// No description provided for @importReading.
  ///
  /// In en, this message translates to:
  /// **'Reading the document…'**
  String get importReading;

  /// No description provided for @importNeedsConnection.
  ///
  /// In en, this message translates to:
  /// **'Importing needs a connection.'**
  String get importNeedsConnection;

  /// No description provided for @importFileNotSupported.
  ///
  /// In en, this message translates to:
  /// **'This file cannot be read. Save it as .xlsx or CSV and try again.'**
  String get importFileNotSupported;

  /// No description provided for @importFileTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This file is too large: up to 5 MB.'**
  String get importFileTooLarge;

  /// No description provided for @importNothingFound.
  ///
  /// In en, this message translates to:
  /// **'No rows were found in this document.'**
  String get importNothingFound;

  /// No description provided for @importTooManyRows.
  ///
  /// In en, this message translates to:
  /// **'This document has {count} rows. Import up to {max} at a time: split it, for example one file per building.'**
  String importTooManyRows(int count, int max);

  /// No description provided for @importColumnsTitle.
  ///
  /// In en, this message translates to:
  /// **'Match the columns'**
  String get importColumnsTitle;

  /// No description provided for @importColumnsHelp.
  ///
  /// In en, this message translates to:
  /// **'Say what each column holds. Columns you leave out are not imported.'**
  String get importColumnsHelp;

  /// No description provided for @importFirstRowHeadings.
  ///
  /// In en, this message translates to:
  /// **'The first row holds the headings'**
  String get importFirstRowHeadings;

  /// No description provided for @importColumn.
  ///
  /// In en, this message translates to:
  /// **'Column {number}'**
  String importColumn(int number);

  /// No description provided for @importColumnSample.
  ///
  /// In en, this message translates to:
  /// **'For example: {values}'**
  String importColumnSample(String values);

  /// No description provided for @importColumnHolds.
  ///
  /// In en, this message translates to:
  /// **'Holds'**
  String get importColumnHolds;

  /// No description provided for @importColumnLeaveOut.
  ///
  /// In en, this message translates to:
  /// **'Leave out'**
  String get importColumnLeaveOut;

  /// No description provided for @importColumnsNeeded.
  ///
  /// In en, this message translates to:
  /// **'Choose the columns with the tenant\'s name and the unit.'**
  String get importColumnsNeeded;

  /// No description provided for @importFieldBuildingAddress.
  ///
  /// In en, this message translates to:
  /// **'Building address'**
  String get importFieldBuildingAddress;

  /// No description provided for @importFieldBalanceOwed.
  ///
  /// In en, this message translates to:
  /// **'Owed before (opening balance)'**
  String get importFieldBalanceOwed;

  /// No description provided for @importFieldBalanceDueDate.
  ///
  /// In en, this message translates to:
  /// **'Owed since'**
  String get importFieldBalanceDueDate;

  /// No description provided for @importFieldDepositPaid.
  ///
  /// In en, this message translates to:
  /// **'Deposit paid'**
  String get importFieldDepositPaid;

  /// No description provided for @importFieldRentPeriod.
  ///
  /// In en, this message translates to:
  /// **'Rent period'**
  String get importFieldRentPeriod;

  /// No description provided for @importFieldNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get importFieldNotes;

  /// No description provided for @importReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Review the import'**
  String get importReviewTitle;

  /// No description provided for @importReviewHelp.
  ///
  /// In en, this message translates to:
  /// **'Nothing is saved until you import. Open a row to correct it or leave it out.'**
  String get importReviewHelp;

  /// No description provided for @importDefaultsTitle.
  ///
  /// In en, this message translates to:
  /// **'For rows that do not say'**
  String get importDefaultsTitle;

  /// No description provided for @importDefaultBuilding.
  ///
  /// In en, this message translates to:
  /// **'Building'**
  String get importDefaultBuilding;

  /// No description provided for @importBuildingFromDocument.
  ///
  /// In en, this message translates to:
  /// **'As in the document'**
  String get importBuildingFromDocument;

  /// No description provided for @importNoDefault.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get importNoDefault;

  /// No description provided for @importCheck.
  ///
  /// In en, this message translates to:
  /// **'Check the rows'**
  String get importCheck;

  /// No description provided for @importChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking {count, plural, =1{1 row} other{{count} rows}}…'**
  String importChecking(int count);

  /// No description provided for @importSave.
  ///
  /// In en, this message translates to:
  /// **'Import {count, plural, =1{1 row} other{{count} rows}}'**
  String importSave(int count);

  /// No description provided for @importSaving.
  ///
  /// In en, this message translates to:
  /// **'Importing…'**
  String get importSaving;

  /// No description provided for @importAllReady.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The row is ready.} other{All {count} rows are ready.}}'**
  String importAllReady(int count);

  /// No description provided for @importNoRowIncluded.
  ///
  /// In en, this message translates to:
  /// **'Every row is left out.'**
  String get importNoRowIncluded;

  /// No description provided for @importNoLongerValid.
  ///
  /// In en, this message translates to:
  /// **'Some rows are no longer valid. Check the rows again.'**
  String get importNoLongerValid;

  /// No description provided for @importConfirmUnsure.
  ///
  /// In en, this message translates to:
  /// **'Open the rows marked \"to check\", confirm their values, then check the rows again.'**
  String get importConfirmUnsure;

  /// No description provided for @importRowReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get importRowReady;

  /// No description provided for @importRowToFix.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 to fix} other{{count} to fix}}'**
  String importRowToFix(int count);

  /// No description provided for @importRowToCheck.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 to check} other{{count} to check}}'**
  String importRowToCheck(int count);

  /// No description provided for @importRowNotChecked.
  ///
  /// In en, this message translates to:
  /// **'Not checked yet'**
  String get importRowNotChecked;

  /// No description provided for @importRowLeftOut.
  ///
  /// In en, this message translates to:
  /// **'Left out'**
  String get importRowLeftOut;

  /// No description provided for @importRowTitle.
  ///
  /// In en, this message translates to:
  /// **'Row {number}'**
  String importRowTitle(int number);

  /// No description provided for @importUnsureNote.
  ///
  /// In en, this message translates to:
  /// **'The phone was unsure of this value: check it.'**
  String get importUnsureNote;

  /// No description provided for @importUnreadableNote.
  ///
  /// In en, this message translates to:
  /// **'This value cannot be read. Correct it.'**
  String get importUnreadableNote;

  /// No description provided for @importCreditNote.
  ///
  /// In en, this message translates to:
  /// **'Paid ahead: leave this empty and record a payment after the import.'**
  String get importCreditNote;

  /// No description provided for @importLeaveOut.
  ///
  /// In en, this message translates to:
  /// **'Leave this row out'**
  String get importLeaveOut;

  /// No description provided for @importSameTenantAs.
  ///
  /// In en, this message translates to:
  /// **'Same tenant as row {row}'**
  String importSameTenantAs(int row);

  /// No description provided for @importTenantExists.
  ///
  /// In en, this message translates to:
  /// **'{name} already has this phone number or email.'**
  String importTenantExists(String name);

  /// No description provided for @importLinkTenant.
  ///
  /// In en, this message translates to:
  /// **'Link to {name}'**
  String importLinkTenant(String name);

  /// No description provided for @importLinkedTo.
  ///
  /// In en, this message translates to:
  /// **'Linked to {name}'**
  String importLinkedTo(String name);

  /// No description provided for @importUnlinkTenant.
  ///
  /// In en, this message translates to:
  /// **'Remove the link'**
  String get importUnlinkTenant;

  /// No description provided for @importSeePhoto.
  ///
  /// In en, this message translates to:
  /// **'See the photo'**
  String get importSeePhoto;

  /// No description provided for @importDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Import complete'**
  String get importDoneTitle;

  /// No description provided for @importDoneText.
  ///
  /// In en, this message translates to:
  /// **'Imported {tenants, plural, =1{1 tenant} other{{tenants} tenants}} and {leases, plural, =1{1 lease} other{{leases} leases}}, with {units, plural, =1{1 new unit} other{{units} new units}} and {buildings, plural, =1{1 new building} other{{buildings} new buildings}}. They appear on this phone after the next sync.'**
  String importDoneText(int tenants, int leases, int units, int buildings);

  /// No description provided for @navInbox.
  ///
  /// In en, this message translates to:
  /// **'Inbox'**
  String get navInbox;

  /// No description provided for @inboxTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get inboxTitle;

  /// No description provided for @inboxEmpty.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get inboxEmpty;

  /// No description provided for @inboxEmptyText.
  ///
  /// In en, this message translates to:
  /// **'Reminders, payments and messages appear here.'**
  String get inboxEmptyText;

  /// No description provided for @inboxMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get inboxMarkAllRead;

  /// No description provided for @inboxUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get inboxUnread;

  /// No description provided for @pushCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Get rent reminders and receipts'**
  String get pushCardTitle;

  /// No description provided for @pushCardText.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications so you hear about payments, rent due and messages, even when the app is closed.'**
  String get pushCardText;

  /// No description provided for @pushAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get pushAllow;

  /// No description provided for @pushNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get pushNotNow;

  /// No description provided for @pushOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off'**
  String get pushOffTitle;

  /// No description provided for @pushOffText.
  ///
  /// In en, this message translates to:
  /// **'You will miss rent reminders and payment confirmations.'**
  String get pushOffText;

  /// No description provided for @pushTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get pushTurnOn;

  /// No description provided for @pushStatusOn.
  ///
  /// In en, this message translates to:
  /// **'On: reminders and payments reach this phone.'**
  String get pushStatusOn;

  /// No description provided for @pushStatusOff.
  ///
  /// In en, this message translates to:
  /// **'Off: you see notifications only when you open the app.'**
  String get pushStatusOff;

  /// No description provided for @pushStatusUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This phone cannot receive notifications: you see them when you open the app.'**
  String get pushStatusUnavailable;

  /// No description provided for @channelMoney.
  ///
  /// In en, this message translates to:
  /// **'Payments and charges'**
  String get channelMoney;

  /// No description provided for @channelMoneyText.
  ///
  /// In en, this message translates to:
  /// **'Payments recorded, charges, deposits and reversals.'**
  String get channelMoneyText;

  /// No description provided for @channelReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get channelReminders;

  /// No description provided for @channelRemindersText.
  ///
  /// In en, this message translates to:
  /// **'Rent due, late rent and lease dates.'**
  String get channelRemindersText;

  /// No description provided for @channelActions.
  ///
  /// In en, this message translates to:
  /// **'Actions needed'**
  String get channelActions;

  /// No description provided for @channelActionsText.
  ///
  /// In en, this message translates to:
  /// **'Requests to join and leases to confirm.'**
  String get channelActionsText;

  /// No description provided for @channelAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get channelAccount;

  /// No description provided for @channelAccountText.
  ///
  /// In en, this message translates to:
  /// **'Your access, your role and changes not saved.'**
  String get channelAccountText;

  /// No description provided for @channelAnnouncements.
  ///
  /// In en, this message translates to:
  /// **'Announcements'**
  String get channelAnnouncements;

  /// No description provided for @channelAnnouncementsText.
  ///
  /// In en, this message translates to:
  /// **'Messages from your landlord to your building.'**
  String get channelAnnouncementsText;

  /// No description provided for @notifWho.
  ///
  /// In en, this message translates to:
  /// **'{tenant} ({place})'**
  String notifWho(String tenant, String place);

  /// No description provided for @notifChargeIssued.
  ///
  /// In en, this message translates to:
  /// **'New charge'**
  String get notifChargeIssued;

  /// No description provided for @notifChargeIssuedText.
  ///
  /// In en, this message translates to:
  /// **'{charge} of {amount} for {place}, due on {date}.'**
  String notifChargeIssuedText(
    String charge,
    String amount,
    String place,
    String date,
  );

  /// No description provided for @notifPaymentRecorded.
  ///
  /// In en, this message translates to:
  /// **'Payment recorded'**
  String get notifPaymentRecorded;

  /// No description provided for @notifPaymentRecordedText.
  ///
  /// In en, this message translates to:
  /// **'{amount} paid on {date} for {place}.'**
  String notifPaymentRecordedText(String amount, String date, String place);

  /// No description provided for @notifReversed.
  ///
  /// In en, this message translates to:
  /// **'A record was reversed'**
  String get notifReversed;

  /// No description provided for @notifReversedText.
  ///
  /// In en, this message translates to:
  /// **'{record} of {amount} for {place} was reversed: {reason}'**
  String notifReversedText(
    String record,
    String amount,
    String place,
    String reason,
  );

  /// No description provided for @notifDeposit.
  ///
  /// In en, this message translates to:
  /// **'Deposit update'**
  String get notifDeposit;

  /// No description provided for @notifDepositText.
  ///
  /// In en, this message translates to:
  /// **'{entry}: {amount} for {place}.'**
  String notifDepositText(String entry, String amount, String place);

  /// No description provided for @notifLeaseToConfirm.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your lease'**
  String get notifLeaseToConfirm;

  /// No description provided for @notifLeaseToConfirmText.
  ///
  /// In en, this message translates to:
  /// **'Check the terms of your lease for {place} and confirm them.'**
  String notifLeaseToConfirmText(String place);

  /// No description provided for @notifLeaseConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Lease confirmed'**
  String get notifLeaseConfirmed;

  /// No description provided for @notifLeaseConfirmedText.
  ///
  /// In en, this message translates to:
  /// **'{tenant} confirmed the lease for {place}.'**
  String notifLeaseConfirmedText(String tenant, String place);

  /// No description provided for @notifLeaseEnded.
  ///
  /// In en, this message translates to:
  /// **'Lease ended'**
  String get notifLeaseEnded;

  /// No description provided for @notifLeaseEndedText.
  ///
  /// In en, this message translates to:
  /// **'Your lease for {place} ended on {date}.'**
  String notifLeaseEndedText(String place, String date);

  /// No description provided for @notifJoinRequest.
  ///
  /// In en, this message translates to:
  /// **'New request to join'**
  String get notifJoinRequest;

  /// No description provided for @notifJoinRequestText.
  ///
  /// In en, this message translates to:
  /// **'{name} asks to join as a tenant.'**
  String notifJoinRequestText(String name);

  /// No description provided for @notifJoinRequestMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} asks to join as a tenant: {message}'**
  String notifJoinRequestMessage(String name, String message);

  /// No description provided for @notifJoinAccepted.
  ///
  /// In en, this message translates to:
  /// **'Request accepted'**
  String get notifJoinAccepted;

  /// No description provided for @notifJoinAcceptedText.
  ///
  /// In en, this message translates to:
  /// **'{organisation} accepted your request.'**
  String notifJoinAcceptedText(String organisation);

  /// No description provided for @notifJoinDeclined.
  ///
  /// In en, this message translates to:
  /// **'Request declined'**
  String get notifJoinDeclined;

  /// No description provided for @notifJoinDeclinedText.
  ///
  /// In en, this message translates to:
  /// **'{organisation} declined your request.'**
  String notifJoinDeclinedText(String organisation);

  /// No description provided for @notifLandlordApproved.
  ///
  /// In en, this message translates to:
  /// **'You are approved as a landlord'**
  String get notifLandlordApproved;

  /// No description provided for @notifLandlordApprovedText.
  ///
  /// In en, this message translates to:
  /// **'You can now add your properties and tenants.'**
  String get notifLandlordApprovedText;

  /// No description provided for @notifLandlordRefused.
  ///
  /// In en, this message translates to:
  /// **'Landlord request not approved'**
  String get notifLandlordRefused;

  /// No description provided for @notifLandlordRefusedText.
  ///
  /// In en, this message translates to:
  /// **'Reason: {reason}'**
  String notifLandlordRefusedText(String reason);

  /// No description provided for @notifMemberAdded.
  ///
  /// In en, this message translates to:
  /// **'Added to {organisation}'**
  String notifMemberAdded(String organisation);

  /// No description provided for @notifRoleChanged.
  ///
  /// In en, this message translates to:
  /// **'Your role changed'**
  String get notifRoleChanged;

  /// No description provided for @notifRoleText.
  ///
  /// In en, this message translates to:
  /// **'Your role at {organisation}: {role}.'**
  String notifRoleText(String organisation, String role);

  /// No description provided for @notifRentDue.
  ///
  /// In en, this message translates to:
  /// **'Rent due today'**
  String get notifRentDue;

  /// No description provided for @notifRentDueText.
  ///
  /// In en, this message translates to:
  /// **'{amount} is due today for {place}.'**
  String notifRentDueText(String amount, String place);

  /// No description provided for @notifRentLate.
  ///
  /// In en, this message translates to:
  /// **'Rent is late'**
  String get notifRentLate;

  /// No description provided for @notifRentLateText.
  ///
  /// In en, this message translates to:
  /// **'{amount} for {place} is unpaid since {date}.'**
  String notifRentLateText(String amount, String place, String date);

  /// No description provided for @notifTenantLate.
  ///
  /// In en, this message translates to:
  /// **'A tenant is late'**
  String get notifTenantLate;

  /// No description provided for @notifTenantReminded.
  ///
  /// In en, this message translates to:
  /// **'Tenant reminded again'**
  String get notifTenantReminded;

  /// No description provided for @notifTenantRemindedText.
  ///
  /// In en, this message translates to:
  /// **'Reminded again: {amount} for {place} unpaid since {date}.'**
  String notifTenantRemindedText(String amount, String place, String date);

  /// No description provided for @notifLeaseEnding.
  ///
  /// In en, this message translates to:
  /// **'Lease ending soon'**
  String get notifLeaseEnding;

  /// No description provided for @notifLeaseEndingText.
  ///
  /// In en, this message translates to:
  /// **'The lease of {place} ends on {date}.'**
  String notifLeaseEndingText(String place, String date);

  /// No description provided for @notifNoticeDeadline.
  ///
  /// In en, this message translates to:
  /// **'Notice deadline soon'**
  String get notifNoticeDeadline;

  /// No description provided for @notifNoticeDeadlineText.
  ///
  /// In en, this message translates to:
  /// **'Last day to give notice for {place}: {date}.'**
  String notifNoticeDeadlineText(String place, String date);

  /// No description provided for @notifAnnouncementFrom.
  ///
  /// In en, this message translates to:
  /// **'From {sender}'**
  String notifAnnouncementFrom(String sender);

  /// No description provided for @notifChangeRefused.
  ///
  /// In en, this message translates to:
  /// **'Change not saved'**
  String get notifChangeRefused;

  /// No description provided for @notifChangeRefusedText.
  ///
  /// In en, this message translates to:
  /// **'Your offline change to {record} was not saved: someone changed it after you.'**
  String notifChangeRefusedText(String record);

  /// No description provided for @notifSomeRecord.
  ///
  /// In en, this message translates to:
  /// **'a record'**
  String get notifSomeRecord;

  /// No description provided for @notifYouEntered.
  ///
  /// In en, this message translates to:
  /// **'What you entered'**
  String get notifYouEntered;

  /// No description provided for @notifFieldName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get notifFieldName;

  /// No description provided for @notifFieldEndedOn.
  ///
  /// In en, this message translates to:
  /// **'Ended on'**
  String get notifFieldEndedOn;

  /// No description provided for @notifApplyAgain.
  ///
  /// In en, this message translates to:
  /// **'Apply again'**
  String get notifApplyAgain;

  /// No description provided for @notifAppliedAgain.
  ///
  /// In en, this message translates to:
  /// **'Sent again. It shows once synced.'**
  String get notifAppliedAgain;

  /// No description provided for @notifRefusedGone.
  ///
  /// In en, this message translates to:
  /// **'What you entered is no longer kept (50 days have passed).'**
  String get notifRefusedGone;

  /// No description provided for @notifUnknown.
  ///
  /// In en, this message translates to:
  /// **'New notification'**
  String get notifUnknown;

  /// No description provided for @notifUnknownText.
  ///
  /// In en, this message translates to:
  /// **'Update the app to see it.'**
  String get notifUnknownText;

  /// No description provided for @notifOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get notifOpen;

  /// No description provided for @announceNew.
  ///
  /// In en, this message translates to:
  /// **'New announcement'**
  String get announceNew;

  /// No description provided for @announceTo.
  ///
  /// In en, this message translates to:
  /// **'Send to'**
  String get announceTo;

  /// No description provided for @announceAllBuildings.
  ///
  /// In en, this message translates to:
  /// **'All buildings'**
  String get announceAllBuildings;

  /// No description provided for @announceTitleField.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get announceTitleField;

  /// No description provided for @announceBody.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get announceBody;

  /// No description provided for @announceSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get announceSend;

  /// No description provided for @announceConfirm.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Send to 1 tenant?} other{Send to {count} tenants?}}'**
  String announceConfirm(int count);

  /// No description provided for @announceConfirmText.
  ///
  /// In en, this message translates to:
  /// **'Tenants with the app and a running lease there receive it. It cannot be changed once sent.'**
  String get announceConfirmText;

  /// No description provided for @announceNobody.
  ///
  /// In en, this message translates to:
  /// **'No tenant there has the app with a running lease yet.'**
  String get announceNobody;

  /// No description provided for @announceSent.
  ///
  /// In en, this message translates to:
  /// **'Announcement sent'**
  String get announceSent;

  /// No description provided for @announceSentList.
  ///
  /// In en, this message translates to:
  /// **'Sent announcements'**
  String get announceSentList;

  /// No description provided for @announceSentTo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{To 1 tenant} other{To {count} tenants}}'**
  String announceSentTo(int count);

  /// No description provided for @announceNoneSent.
  ///
  /// In en, this message translates to:
  /// **'No announcements sent yet'**
  String get announceNoneSent;

  /// No description provided for @announceNeedsConnection.
  ///
  /// In en, this message translates to:
  /// **'Sending an announcement needs a connection.'**
  String get announceNeedsConnection;

  /// No description provided for @navRepairs.
  ///
  /// In en, this message translates to:
  /// **'Repairs'**
  String get navRepairs;

  /// No description provided for @repairCategoryWater.
  ///
  /// In en, this message translates to:
  /// **'Water and plumbing'**
  String get repairCategoryWater;

  /// No description provided for @repairCategoryElectricity.
  ///
  /// In en, this message translates to:
  /// **'Electricity'**
  String get repairCategoryElectricity;

  /// No description provided for @repairCategoryAppliances.
  ///
  /// In en, this message translates to:
  /// **'Appliances'**
  String get repairCategoryAppliances;

  /// No description provided for @repairCategoryOpenings.
  ///
  /// In en, this message translates to:
  /// **'Doors, windows and locks'**
  String get repairCategoryOpenings;

  /// No description provided for @repairCategoryStructure.
  ///
  /// In en, this message translates to:
  /// **'Walls, roof and floors'**
  String get repairCategoryStructure;

  /// No description provided for @repairCategoryPests.
  ///
  /// In en, this message translates to:
  /// **'Pests'**
  String get repairCategoryPests;

  /// No description provided for @repairCategoryCleaning.
  ///
  /// In en, this message translates to:
  /// **'Cleaning and waste'**
  String get repairCategoryCleaning;

  /// No description provided for @repairCategorySecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get repairCategorySecurity;

  /// No description provided for @repairCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get repairCategoryOther;

  /// No description provided for @repairUrgencyEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency'**
  String get repairUrgencyEmergency;

  /// No description provided for @repairUrgencyEmergencyHint.
  ///
  /// In en, this message translates to:
  /// **'Danger, flooding, no water or power, or the place cannot be locked.'**
  String get repairUrgencyEmergencyHint;

  /// No description provided for @repairUrgencyUrgent.
  ///
  /// In en, this message translates to:
  /// **'Urgent'**
  String get repairUrgencyUrgent;

  /// No description provided for @repairUrgencyUrgentHint.
  ///
  /// In en, this message translates to:
  /// **'To fix within a few days.'**
  String get repairUrgencyUrgentHint;

  /// No description provided for @repairUrgencyNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get repairUrgencyNormal;

  /// No description provided for @repairUrgencyNormalHint.
  ///
  /// In en, this message translates to:
  /// **'Can wait for a convenient time.'**
  String get repairUrgencyNormalHint;

  /// No description provided for @repairStatusReported.
  ///
  /// In en, this message translates to:
  /// **'Reported'**
  String get repairStatusReported;

  /// No description provided for @repairStatusAssigned.
  ///
  /// In en, this message translates to:
  /// **'Assigned'**
  String get repairStatusAssigned;

  /// No description provided for @repairStatusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get repairStatusInProgress;

  /// No description provided for @repairStatusDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get repairStatusDone;

  /// No description provided for @repairStatusConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get repairStatusConfirmed;

  /// No description provided for @repairStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get repairStatusCancelled;

  /// No description provided for @repairsOpen.
  ///
  /// In en, this message translates to:
  /// **'Open ({count})'**
  String repairsOpen(int count);

  /// No description provided for @repairsClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed ({count})'**
  String repairsClosed(int count);

  /// No description provided for @repairsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No repairs'**
  String get repairsEmptyTitle;

  /// No description provided for @repairsEmptyText.
  ///
  /// In en, this message translates to:
  /// **'Problems reported by tenants, staff or you appear here.'**
  String get repairsEmptyText;

  /// No description provided for @myRepairsEmptyText.
  ///
  /// In en, this message translates to:
  /// **'Report a problem in your home and follow it here.'**
  String get myRepairsEmptyText;

  /// No description provided for @repairsNoneClosed.
  ///
  /// In en, this message translates to:
  /// **'No closed repairs yet.'**
  String get repairsNoneClosed;

  /// No description provided for @repairReport.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get repairReport;

  /// No description provided for @repairCommonAreas.
  ///
  /// In en, this message translates to:
  /// **'Common areas'**
  String get repairCommonAreas;

  /// No description provided for @repairReportedBy.
  ///
  /// In en, this message translates to:
  /// **'Reported by {name} on {date}'**
  String repairReportedBy(String name, String date);

  /// No description provided for @repairFieldWhere.
  ///
  /// In en, this message translates to:
  /// **'Where'**
  String get repairFieldWhere;

  /// No description provided for @repairFieldCategory.
  ///
  /// In en, this message translates to:
  /// **'What it is about'**
  String get repairFieldCategory;

  /// No description provided for @repairFieldUrgency.
  ///
  /// In en, this message translates to:
  /// **'How urgent'**
  String get repairFieldUrgency;

  /// No description provided for @repairFieldDescription.
  ///
  /// In en, this message translates to:
  /// **'What is wrong'**
  String get repairFieldDescription;

  /// No description provided for @repairFieldDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'For example: the kitchen tap leaks all the time.'**
  String get repairFieldDescriptionHint;

  /// No description provided for @repairDescriptionNeeded.
  ///
  /// In en, this message translates to:
  /// **'Say what is wrong.'**
  String get repairDescriptionNeeded;

  /// No description provided for @repairFieldMayEnter.
  ///
  /// In en, this message translates to:
  /// **'Someone may come in while the tenant is away'**
  String get repairFieldMayEnter;

  /// No description provided for @repairFieldMayEnterMine.
  ///
  /// In en, this message translates to:
  /// **'Someone may come in while I am away'**
  String get repairFieldMayEnterMine;

  /// No description provided for @repairFieldVisitTimes.
  ///
  /// In en, this message translates to:
  /// **'Best time to visit (optional)'**
  String get repairFieldVisitTimes;

  /// No description provided for @repairFieldVisitTimesHint.
  ///
  /// In en, this message translates to:
  /// **'For example: weekdays after 5 pm'**
  String get repairFieldVisitTimesHint;

  /// No description provided for @repairEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Change the details'**
  String get repairEditTitle;

  /// No description provided for @repairMayEnterNo.
  ///
  /// In en, this message translates to:
  /// **'Only when the tenant is home'**
  String get repairMayEnterNo;

  /// No description provided for @repairAssignedTo.
  ///
  /// In en, this message translates to:
  /// **'Assigned to'**
  String get repairAssignedTo;

  /// No description provided for @repairNotAssigned.
  ///
  /// In en, this message translates to:
  /// **'Not assigned yet'**
  String get repairNotAssigned;

  /// No description provided for @repairWorkerPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get repairWorkerPhone;

  /// No description provided for @repairPhotosProblem.
  ///
  /// In en, this message translates to:
  /// **'Photos of the problem'**
  String get repairPhotosProblem;

  /// No description provided for @repairPhotosWork.
  ///
  /// In en, this message translates to:
  /// **'Photos of the work done'**
  String get repairPhotosWork;

  /// No description provided for @repairHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get repairHistory;

  /// No description provided for @repairActionAssign.
  ///
  /// In en, this message translates to:
  /// **'Assign'**
  String get repairActionAssign;

  /// No description provided for @repairActionStart.
  ///
  /// In en, this message translates to:
  /// **'Start work'**
  String get repairActionStart;

  /// No description provided for @repairActionDone.
  ///
  /// In en, this message translates to:
  /// **'Mark done'**
  String get repairActionDone;

  /// No description provided for @repairActionConfirm.
  ///
  /// In en, this message translates to:
  /// **'It is fixed'**
  String get repairActionConfirm;

  /// No description provided for @repairActionNotFixed.
  ///
  /// In en, this message translates to:
  /// **'Not fixed'**
  String get repairActionNotFixed;

  /// No description provided for @repairActionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel the repair'**
  String get repairActionCancel;

  /// No description provided for @repairActionNote.
  ///
  /// In en, this message translates to:
  /// **'Add a note'**
  String get repairActionNote;

  /// No description provided for @repairHistoryReported.
  ///
  /// In en, this message translates to:
  /// **'Reported by {name}'**
  String repairHistoryReported(String name);

  /// No description provided for @repairHistoryChanged.
  ///
  /// In en, this message translates to:
  /// **'{name} changed the details'**
  String repairHistoryChanged(String name);

  /// No description provided for @repairHistoryAssigned.
  ///
  /// In en, this message translates to:
  /// **'{name} assigned it to {assignee}'**
  String repairHistoryAssigned(String name, String assignee);

  /// No description provided for @repairHistoryStarted.
  ///
  /// In en, this message translates to:
  /// **'{name} started the work'**
  String repairHistoryStarted(String name);

  /// No description provided for @repairHistoryDone.
  ///
  /// In en, this message translates to:
  /// **'{name} marked it done'**
  String repairHistoryDone(String name);

  /// No description provided for @repairHistoryConfirmed.
  ///
  /// In en, this message translates to:
  /// **'{name} confirmed it is fixed'**
  String repairHistoryConfirmed(String name);

  /// No description provided for @repairHistoryNotFixed.
  ///
  /// In en, this message translates to:
  /// **'{name} said it is not fixed'**
  String repairHistoryNotFixed(String name);

  /// No description provided for @repairHistoryCancelled.
  ///
  /// In en, this message translates to:
  /// **'{name} cancelled it'**
  String repairHistoryCancelled(String name);

  /// No description provided for @repairHistoryNote.
  ///
  /// In en, this message translates to:
  /// **'{name} added a note'**
  String repairHistoryNote(String name);

  /// No description provided for @repairYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get repairYou;

  /// No description provided for @repairRating.
  ///
  /// In en, this message translates to:
  /// **'Rating: {rating} out of 5'**
  String repairRating(int rating);

  /// No description provided for @repairWhy.
  ///
  /// In en, this message translates to:
  /// **'Say why'**
  String get repairWhy;

  /// No description provided for @repairWhyNeeded.
  ///
  /// In en, this message translates to:
  /// **'Say why.'**
  String get repairWhyNeeded;

  /// No description provided for @repairDoneNote.
  ///
  /// In en, this message translates to:
  /// **'What was done (optional)'**
  String get repairDoneNote;

  /// No description provided for @repairAssignTitle.
  ///
  /// In en, this message translates to:
  /// **'Who fixes it?'**
  String get repairAssignTitle;

  /// No description provided for @repairAssignMember.
  ///
  /// In en, this message translates to:
  /// **'Someone in your team'**
  String get repairAssignMember;

  /// No description provided for @repairAssignWorker.
  ///
  /// In en, this message translates to:
  /// **'Someone from outside'**
  String get repairAssignWorker;

  /// No description provided for @repairWorkerName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get repairWorkerName;

  /// No description provided for @repairWorkerNameNeeded.
  ///
  /// In en, this message translates to:
  /// **'Give their name.'**
  String get repairWorkerNameNeeded;

  /// No description provided for @repairWorkerPhoneOptional.
  ///
  /// In en, this message translates to:
  /// **'Phone (optional)'**
  String get repairWorkerPhoneOptional;

  /// No description provided for @repairChooseMember.
  ///
  /// In en, this message translates to:
  /// **'Choose a person.'**
  String get repairChooseMember;

  /// No description provided for @repairConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Is it fixed?'**
  String get repairConfirmTitle;

  /// No description provided for @repairRateLabel.
  ///
  /// In en, this message translates to:
  /// **'How was the work? (optional)'**
  String get repairRateLabel;

  /// No description provided for @repairStars.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 star} other{{count} stars}}'**
  String repairStars(int count);

  /// No description provided for @repairCommentOptional.
  ///
  /// In en, this message translates to:
  /// **'Comment (optional)'**
  String get repairCommentOptional;

  /// No description provided for @repairCancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this repair?'**
  String get repairCancelTitle;

  /// No description provided for @repairNotFixedTitle.
  ///
  /// In en, this message translates to:
  /// **'What is still wrong?'**
  String get repairNotFixedTitle;

  /// No description provided for @repairDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Mark the repair done?'**
  String get repairDoneTitle;

  /// No description provided for @repairCosts.
  ///
  /// In en, this message translates to:
  /// **'Costs'**
  String get repairCosts;

  /// No description provided for @repairCostsTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get repairCostsTotal;

  /// No description provided for @repairCostRecord.
  ///
  /// In en, this message translates to:
  /// **'Record a cost'**
  String get repairCostRecord;

  /// No description provided for @repairCostTitle.
  ///
  /// In en, this message translates to:
  /// **'Repair cost'**
  String get repairCostTitle;

  /// No description provided for @repairCostPaidTo.
  ///
  /// In en, this message translates to:
  /// **'Paid to (optional)'**
  String get repairCostPaidTo;

  /// No description provided for @repairCostReverseTitle.
  ///
  /// In en, this message translates to:
  /// **'Reverse this cost?'**
  String get repairCostReverseTitle;

  /// No description provided for @repairCostsNone.
  ///
  /// In en, this message translates to:
  /// **'No costs recorded.'**
  String get repairCostsNone;

  /// No description provided for @tenantHomeRepairs.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 repair in progress} other{{count} repairs in progress}}'**
  String tenantHomeRepairs(int count);

  /// No description provided for @repairTenantDoneHint.
  ///
  /// In en, this message translates to:
  /// **'The work is marked done. Is it fixed?'**
  String get repairTenantDoneHint;

  /// No description provided for @channelRepairs.
  ///
  /// In en, this message translates to:
  /// **'Repairs'**
  String get channelRepairs;

  /// No description provided for @channelRepairsText.
  ///
  /// In en, this message translates to:
  /// **'Repair requests and how they progress.'**
  String get channelRepairsText;

  /// No description provided for @notifRepairReported.
  ///
  /// In en, this message translates to:
  /// **'New repair request'**
  String get notifRepairReported;

  /// No description provided for @notifRepairEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency repair request'**
  String get notifRepairEmergency;

  /// No description provided for @notifRepairReportedText.
  ///
  /// In en, this message translates to:
  /// **'{category} at {place}, reported by {name}.'**
  String notifRepairReportedText(String category, String place, String name);

  /// No description provided for @notifRepairLoggedText.
  ///
  /// In en, this message translates to:
  /// **'Your landlord logged a repair for you: {category} at {place}.'**
  String notifRepairLoggedText(String category, String place);

  /// No description provided for @notifRepairChanged.
  ///
  /// In en, this message translates to:
  /// **'Repair details changed'**
  String get notifRepairChanged;

  /// No description provided for @notifRepairChangedText.
  ///
  /// In en, this message translates to:
  /// **'{category} at {place}: {name} changed the details.'**
  String notifRepairChangedText(String category, String place, String name);

  /// No description provided for @notifRepairAssigned.
  ///
  /// In en, this message translates to:
  /// **'Repair assigned to you'**
  String get notifRepairAssigned;

  /// No description provided for @notifRepairPlaceText.
  ///
  /// In en, this message translates to:
  /// **'{category} at {place}.'**
  String notifRepairPlaceText(String category, String place);

  /// No description provided for @notifRepairMoved.
  ///
  /// In en, this message translates to:
  /// **'Repair moved to someone else'**
  String get notifRepairMoved;

  /// No description provided for @notifRepairMovedText.
  ///
  /// In en, this message translates to:
  /// **'{category} at {place} is now with {assignee}.'**
  String notifRepairMovedText(String category, String place, String assignee);

  /// No description provided for @notifRepairTenantAssigned.
  ///
  /// In en, this message translates to:
  /// **'Your repair was assigned'**
  String get notifRepairTenantAssigned;

  /// No description provided for @notifRepairTenantAssignedText.
  ///
  /// In en, this message translates to:
  /// **'{assignee} will fix {category} at {place}.'**
  String notifRepairTenantAssignedText(
    String assignee,
    String category,
    String place,
  );

  /// No description provided for @notifRepairStarted.
  ///
  /// In en, this message translates to:
  /// **'Repair work started'**
  String get notifRepairStarted;

  /// No description provided for @notifRepairDone.
  ///
  /// In en, this message translates to:
  /// **'Repair marked done'**
  String get notifRepairDone;

  /// No description provided for @notifRepairDoneByText.
  ///
  /// In en, this message translates to:
  /// **'{category} at {place}, by {name}.'**
  String notifRepairDoneByText(String category, String place, String name);

  /// No description provided for @notifRepairDoneTenant.
  ///
  /// In en, this message translates to:
  /// **'Repair done: is it fixed?'**
  String get notifRepairDoneTenant;

  /// No description provided for @notifRepairDoneTenantText.
  ///
  /// In en, this message translates to:
  /// **'{category} at {place}. Confirm it, or say it is not fixed.'**
  String notifRepairDoneTenantText(String category, String place);

  /// No description provided for @notifRepairConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Repair confirmed'**
  String get notifRepairConfirmed;

  /// No description provided for @notifRepairConfirmedText.
  ///
  /// In en, this message translates to:
  /// **'{category} at {place}: the tenant confirmed it is fixed.'**
  String notifRepairConfirmedText(String category, String place);

  /// No description provided for @notifRepairNotFixed.
  ///
  /// In en, this message translates to:
  /// **'Repair not fixed'**
  String get notifRepairNotFixed;

  /// No description provided for @notifRepairNoteText.
  ///
  /// In en, this message translates to:
  /// **'{category} at {place}: {note}'**
  String notifRepairNoteText(String category, String place, String note);

  /// No description provided for @notifRepairCancelled.
  ///
  /// In en, this message translates to:
  /// **'Repair cancelled'**
  String get notifRepairCancelled;

  /// No description provided for @notifRepairNote.
  ///
  /// In en, this message translates to:
  /// **'New note on a repair'**
  String get notifRepairNote;

  /// No description provided for @notifRepairPhotos.
  ///
  /// In en, this message translates to:
  /// **'New photos on a repair'**
  String get notifRepairPhotos;

  /// No description provided for @notifRepairPhotosText.
  ///
  /// In en, this message translates to:
  /// **'{name} added photos: {category} at {place}.'**
  String notifRepairPhotosText(String name, String category, String place);

  /// No description provided for @notifRepairRefused.
  ///
  /// In en, this message translates to:
  /// **'Your repair change was not saved'**
  String get notifRepairRefused;

  /// No description provided for @notifRepairRefusedText.
  ///
  /// In en, this message translates to:
  /// **'{category} at {place} is now {status}: \"{action}\", made offline, was not saved.'**
  String notifRepairRefusedText(
    String category,
    String place,
    String status,
    String action,
  );

  /// No description provided for @notifExpenseRecorded.
  ///
  /// In en, this message translates to:
  /// **'Cost recorded'**
  String get notifExpenseRecorded;

  /// No description provided for @notifExpenseRecordedText.
  ///
  /// In en, this message translates to:
  /// **'{amount} paid for {category} at {place}.'**
  String notifExpenseRecordedText(String amount, String category, String place);

  /// No description provided for @repairFieldBuilding.
  ///
  /// In en, this message translates to:
  /// **'Building'**
  String get repairFieldBuilding;

  /// No description provided for @repairSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get repairSend;

  /// No description provided for @repairDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get repairDetails;

  /// No description provided for @repairGone.
  ///
  /// In en, this message translates to:
  /// **'This repair is no longer here.'**
  String get repairGone;

  /// No description provided for @repairAccess.
  ///
  /// In en, this message translates to:
  /// **'Access'**
  String get repairAccess;

  /// No description provided for @repairSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See repairs'**
  String get repairSeeAll;

  /// No description provided for @channelTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get channelTasks;

  /// No description provided for @channelTasksText.
  ///
  /// In en, this message translates to:
  /// **'Tasks given to you, and when they are done or due.'**
  String get channelTasksText;

  /// No description provided for @notifMemberInvited.
  ///
  /// In en, this message translates to:
  /// **'You are invited'**
  String get notifMemberInvited;

  /// No description provided for @notifMemberInvitedText.
  ///
  /// In en, this message translates to:
  /// **'{organisation} invites you to join as {role}. Answer in Settings.'**
  String notifMemberInvitedText(String organisation, String role);

  /// No description provided for @notifMemberJoined.
  ///
  /// In en, this message translates to:
  /// **'New team member'**
  String get notifMemberJoined;

  /// No description provided for @notifMemberJoinedText.
  ///
  /// In en, this message translates to:
  /// **'{name} joined as {role}.'**
  String notifMemberJoinedText(String name, String role);

  /// No description provided for @notifBuildingsChanged.
  ///
  /// In en, this message translates to:
  /// **'Your buildings changed'**
  String get notifBuildingsChanged;

  /// No description provided for @notifBuildingsChangedText.
  ///
  /// In en, this message translates to:
  /// **'{organisation} changed the buildings you work in.'**
  String notifBuildingsChangedText(String organisation);

  /// No description provided for @notifTaskAssigned.
  ///
  /// In en, this message translates to:
  /// **'New task'**
  String get notifTaskAssigned;

  /// No description provided for @notifTaskAssignedText.
  ///
  /// In en, this message translates to:
  /// **'{name} gave you a task: {title} ({place}).'**
  String notifTaskAssignedText(String name, String title, String place);

  /// No description provided for @notifTaskChanged.
  ///
  /// In en, this message translates to:
  /// **'Task changed'**
  String get notifTaskChanged;

  /// No description provided for @notifTaskChangedText.
  ///
  /// In en, this message translates to:
  /// **'{name} changed {title} ({place}).'**
  String notifTaskChangedText(String name, String title, String place);

  /// No description provided for @notifTaskDone.
  ///
  /// In en, this message translates to:
  /// **'Task done'**
  String get notifTaskDone;

  /// No description provided for @notifTaskDoneText.
  ///
  /// In en, this message translates to:
  /// **'{name} finished {title} ({place}).'**
  String notifTaskDoneText(String name, String title, String place);

  /// No description provided for @notifTaskReopened.
  ///
  /// In en, this message translates to:
  /// **'Task reopened'**
  String get notifTaskReopened;

  /// No description provided for @notifTaskReopenedText.
  ///
  /// In en, this message translates to:
  /// **'{name} reopened {title} ({place}).'**
  String notifTaskReopenedText(String name, String title, String place);

  /// No description provided for @notifTaskCancelled.
  ///
  /// In en, this message translates to:
  /// **'Task cancelled'**
  String get notifTaskCancelled;

  /// No description provided for @notifTaskCancelledText.
  ///
  /// In en, this message translates to:
  /// **'{name} cancelled {title} ({place}).'**
  String notifTaskCancelledText(String name, String title, String place);

  /// No description provided for @notifTaskDue.
  ///
  /// In en, this message translates to:
  /// **'Task due today'**
  String get notifTaskDue;

  /// No description provided for @notifTaskDueText.
  ///
  /// In en, this message translates to:
  /// **'{title} ({place}) is due today.'**
  String notifTaskDueText(String title, String place);

  /// No description provided for @notifTaskOverdue.
  ///
  /// In en, this message translates to:
  /// **'Task overdue'**
  String get notifTaskOverdue;

  /// No description provided for @notifTaskOverdueText.
  ///
  /// In en, this message translates to:
  /// **'{title} ({place}) was due on {date}.'**
  String notifTaskOverdueText(String title, String place, String date);

  /// No description provided for @navMyWork.
  ///
  /// In en, this message translates to:
  /// **'My work'**
  String get navMyWork;

  /// No description provided for @tasksGive.
  ///
  /// In en, this message translates to:
  /// **'Give a task'**
  String get tasksGive;

  /// No description provided for @tasksOpen.
  ///
  /// In en, this message translates to:
  /// **'Open ({count})'**
  String tasksOpen(int count);

  /// No description provided for @tasksClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed ({count})'**
  String tasksClosed(int count);

  /// No description provided for @tasksEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No tasks yet'**
  String get tasksEmptyTitle;

  /// No description provided for @tasksEmptyText.
  ///
  /// In en, this message translates to:
  /// **'Give your team jobs to do, with a due date and photos of the work.'**
  String get tasksEmptyText;

  /// No description provided for @tasksNoneClosed.
  ///
  /// In en, this message translates to:
  /// **'No closed tasks'**
  String get tasksNoneClosed;

  /// No description provided for @taskEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Change the task'**
  String get taskEditTitle;

  /// No description provided for @taskFieldTitle.
  ///
  /// In en, this message translates to:
  /// **'What is to be done'**
  String get taskFieldTitle;

  /// No description provided for @taskFieldDetails.
  ///
  /// In en, this message translates to:
  /// **'Details (optional)'**
  String get taskFieldDetails;

  /// No description provided for @taskFieldAssignee.
  ///
  /// In en, this message translates to:
  /// **'Given to'**
  String get taskFieldAssignee;

  /// No description provided for @taskFieldDue.
  ///
  /// In en, this message translates to:
  /// **'Due date (optional)'**
  String get taskFieldDue;

  /// No description provided for @taskFieldPhotoNeeded.
  ///
  /// In en, this message translates to:
  /// **'A photo of the work is needed'**
  String get taskFieldPhotoNeeded;

  /// No description provided for @taskFieldGivenBy.
  ///
  /// In en, this message translates to:
  /// **'Given by'**
  String get taskFieldGivenBy;

  /// No description provided for @taskStatusOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get taskStatusOpen;

  /// No description provided for @taskStatusDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get taskStatusDone;

  /// No description provided for @taskStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get taskStatusCancelled;

  /// No description provided for @taskDueOn.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String taskDueOn(String date);

  /// No description provided for @taskOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get taskOverdue;

  /// No description provided for @taskActionDone.
  ///
  /// In en, this message translates to:
  /// **'Mark done'**
  String get taskActionDone;

  /// No description provided for @taskActionReopen.
  ///
  /// In en, this message translates to:
  /// **'Reopen'**
  String get taskActionReopen;

  /// No description provided for @taskActionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel the task'**
  String get taskActionCancel;

  /// No description provided for @taskReopenTitle.
  ///
  /// In en, this message translates to:
  /// **'Reopen the task?'**
  String get taskReopenTitle;

  /// No description provided for @taskCancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel the task?'**
  String get taskCancelTitle;

  /// No description provided for @taskPhotoFirst.
  ///
  /// In en, this message translates to:
  /// **'Add a photo of the work first.'**
  String get taskPhotoFirst;

  /// No description provided for @taskPhotosTitle.
  ///
  /// In en, this message translates to:
  /// **'Photos of the work'**
  String get taskPhotosTitle;

  /// No description provided for @taskGone.
  ///
  /// In en, this message translates to:
  /// **'This task is no longer here.'**
  String get taskGone;

  /// No description provided for @taskHistoryCreated.
  ///
  /// In en, this message translates to:
  /// **'{name} gave it to {assignee}'**
  String taskHistoryCreated(String name, String assignee);

  /// No description provided for @taskHistoryChanged.
  ///
  /// In en, this message translates to:
  /// **'{name} changed the details'**
  String taskHistoryChanged(String name);

  /// No description provided for @taskHistoryDone.
  ///
  /// In en, this message translates to:
  /// **'{name} marked it done'**
  String taskHistoryDone(String name);

  /// No description provided for @taskHistoryReopened.
  ///
  /// In en, this message translates to:
  /// **'{name} reopened it'**
  String taskHistoryReopened(String name);

  /// No description provided for @taskHistoryCancelled.
  ///
  /// In en, this message translates to:
  /// **'{name} cancelled it'**
  String taskHistoryCancelled(String name);

  /// No description provided for @myWorkTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks ({count})'**
  String myWorkTasks(int count);

  /// No description provided for @myWorkRepairs.
  ///
  /// In en, this message translates to:
  /// **'Repairs ({count})'**
  String myWorkRepairs(int count);

  /// No description provided for @myWorkEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing to do for now.'**
  String get myWorkEmpty;

  /// No description provided for @teamTitle.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get teamTitle;

  /// No description provided for @teamInvite.
  ///
  /// In en, this message translates to:
  /// **'Invite'**
  String get teamInvite;

  /// No description provided for @teamInvitations.
  ///
  /// In en, this message translates to:
  /// **'Invitations'**
  String get teamInvitations;

  /// No description provided for @teamInvitationPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting until {date}'**
  String teamInvitationPending(String date);

  /// No description provided for @teamInvitationExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get teamInvitationExpired;

  /// No description provided for @teamInvitationDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get teamInvitationDeclined;

  /// No description provided for @teamCancelInvitation.
  ///
  /// In en, this message translates to:
  /// **'Cancel the invitation'**
  String get teamCancelInvitation;

  /// No description provided for @teamBuildingsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No buildings} =1{1 building} other{{count} buildings}}'**
  String teamBuildingsCount(int count);

  /// No description provided for @inviteMemberTitle.
  ///
  /// In en, this message translates to:
  /// **'Invite someone'**
  String get inviteMemberTitle;

  /// No description provided for @inviteContact.
  ///
  /// In en, this message translates to:
  /// **'Phone number or email'**
  String get inviteContact;

  /// No description provided for @inviteContactHint.
  ///
  /// In en, this message translates to:
  /// **'They accept after signing in with it.'**
  String get inviteContactHint;

  /// No description provided for @inviteRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get inviteRole;

  /// No description provided for @inviteJobTitle.
  ///
  /// In en, this message translates to:
  /// **'Job (optional)'**
  String get inviteJobTitle;

  /// No description provided for @inviteBuildings.
  ///
  /// In en, this message translates to:
  /// **'Buildings they work in'**
  String get inviteBuildings;

  /// No description provided for @inviteSend.
  ///
  /// In en, this message translates to:
  /// **'Send the invitation'**
  String get inviteSend;

  /// No description provided for @inviteSent.
  ///
  /// In en, this message translates to:
  /// **'Invitation sent. Ask them to open the app and sign in with {contact}.'**
  String inviteSent(String contact);

  /// No description provided for @jobCaretaker.
  ///
  /// In en, this message translates to:
  /// **'Caretaker'**
  String get jobCaretaker;

  /// No description provided for @jobSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get jobSecurity;

  /// No description provided for @jobCleaner.
  ///
  /// In en, this message translates to:
  /// **'Cleaner'**
  String get jobCleaner;

  /// No description provided for @jobAccountant.
  ///
  /// In en, this message translates to:
  /// **'Accountant'**
  String get jobAccountant;

  /// No description provided for @jobOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get jobOther;

  /// No description provided for @memberNoBuildings.
  ///
  /// In en, this message translates to:
  /// **'No buildings yet: they see only their own tasks and repairs.'**
  String get memberNoBuildings;

  /// No description provided for @memberGone.
  ///
  /// In en, this message translates to:
  /// **'This person is no longer in the team.'**
  String get memberGone;

  /// No description provided for @memberRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from the team'**
  String get memberRemove;

  /// No description provided for @memberRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from the team?'**
  String memberRemoveTitle(String name);

  /// No description provided for @myInvitationTitle.
  ///
  /// In en, this message translates to:
  /// **'Invitation from {organisation}'**
  String myInvitationTitle(String organisation);

  /// No description provided for @myInvitationText.
  ///
  /// In en, this message translates to:
  /// **'{name} invites you to join as {role}.'**
  String myInvitationText(String name, String role);

  /// No description provided for @myInvitationAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get myInvitationAccept;

  /// No description provided for @myInvitationDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get myInvitationDecline;

  /// No description provided for @navExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get navExpenses;

  /// No description provided for @allBuildings.
  ///
  /// In en, this message translates to:
  /// **'All buildings'**
  String get allBuildings;

  /// No description provided for @allCategories.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get allCategories;

  /// No description provided for @periodLabel.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get periodLabel;

  /// No description provided for @periodThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get periodThisMonth;

  /// No description provided for @periodLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last month'**
  String get periodLastMonth;

  /// No description provided for @periodLastThreeMonths.
  ///
  /// In en, this message translates to:
  /// **'Last 3 months'**
  String get periodLastThreeMonths;

  /// No description provided for @periodThisYear.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get periodThisYear;

  /// No description provided for @periodChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose dates'**
  String get periodChoose;

  /// No description provided for @periodTooLong.
  ///
  /// In en, this message translates to:
  /// **'Choose a period of one year at most.'**
  String get periodTooLong;

  /// No description provided for @unitLet.
  ///
  /// In en, this message translates to:
  /// **'Let'**
  String get unitLet;

  /// No description provided for @dashboardDueThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Due this month'**
  String get dashboardDueThisMonth;

  /// No description provided for @dashboardPaidOf.
  ///
  /// In en, this message translates to:
  /// **'{amount} of it paid'**
  String dashboardPaidOf(String amount);

  /// No description provided for @dashboardReceived.
  ///
  /// In en, this message translates to:
  /// **'Received this month: {amount}'**
  String dashboardReceived(String amount);

  /// No description provided for @dashboardOccupancy.
  ///
  /// In en, this message translates to:
  /// **'Units let'**
  String get dashboardOccupancy;

  /// No description provided for @dashboardLetOf.
  ///
  /// In en, this message translates to:
  /// **'{let} of {total}'**
  String dashboardLetOf(int let, int total);

  /// No description provided for @dashboardNoBuildings.
  ///
  /// In en, this message translates to:
  /// **'No buildings yet'**
  String get dashboardNoBuildings;

  /// No description provided for @dashboardNoBuildingsText.
  ///
  /// In en, this message translates to:
  /// **'Add your buildings in Properties to see your rent and units here.'**
  String get dashboardNoBuildingsText;

  /// No description provided for @dashboardNothingNeedsAttention.
  ///
  /// In en, this message translates to:
  /// **'Nothing needs your attention'**
  String get dashboardNothingNeedsAttention;

  /// No description provided for @attentionRepairUnassigned.
  ///
  /// In en, this message translates to:
  /// **'{urgency} · nobody assigned yet'**
  String attentionRepairUnassigned(String urgency);

  /// No description provided for @attentionTaskOverdue.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day overdue} other{{days} days overdue}}, due {date}'**
  String attentionTaskOverdue(int days, String date);

  /// No description provided for @attentionJoinRequest.
  ///
  /// In en, this message translates to:
  /// **'Asks to join as a tenant'**
  String get attentionJoinRequest;

  /// No description provided for @moneyPaidOutThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Paid out this month'**
  String get moneyPaidOutThisMonth;

  /// No description provided for @moneyPaidOutInAll.
  ///
  /// In en, this message translates to:
  /// **'Expenses in all'**
  String get moneyPaidOutInAll;

  /// No description provided for @seeExpenses.
  ///
  /// In en, this message translates to:
  /// **'See expenses'**
  String get seeExpenses;

  /// No description provided for @recordExpense.
  ///
  /// In en, this message translates to:
  /// **'Record expense'**
  String get recordExpense;

  /// No description provided for @expenseCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get expenseCategory;

  /// No description provided for @expenseCategoryNeeded.
  ///
  /// In en, this message translates to:
  /// **'Choose a category.'**
  String get expenseCategoryNeeded;

  /// No description provided for @expenseCategoryRepairs.
  ///
  /// In en, this message translates to:
  /// **'Repairs'**
  String get expenseCategoryRepairs;

  /// No description provided for @expenseCategoryStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff wages'**
  String get expenseCategoryStaff;

  /// No description provided for @expenseCategoryCleaning.
  ///
  /// In en, this message translates to:
  /// **'Cleaning'**
  String get expenseCategoryCleaning;

  /// No description provided for @expenseCategorySecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get expenseCategorySecurity;

  /// No description provided for @expenseCategoryUtilities.
  ///
  /// In en, this message translates to:
  /// **'Utilities'**
  String get expenseCategoryUtilities;

  /// No description provided for @expenseCategoryInsurance.
  ///
  /// In en, this message translates to:
  /// **'Insurance'**
  String get expenseCategoryInsurance;

  /// No description provided for @expenseCategoryTaxesAndFees.
  ///
  /// In en, this message translates to:
  /// **'Taxes and fees'**
  String get expenseCategoryTaxesAndFees;

  /// No description provided for @expenseCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get expenseCategoryOther;

  /// No description provided for @expenseBuilding.
  ///
  /// In en, this message translates to:
  /// **'Building'**
  String get expenseBuilding;

  /// No description provided for @expenseUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get expenseUnit;

  /// No description provided for @expenseWholeBuilding.
  ///
  /// In en, this message translates to:
  /// **'Whole building'**
  String get expenseWholeBuilding;

  /// No description provided for @expenseDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get expenseDetails;

  /// No description provided for @expensePaidTo.
  ///
  /// In en, this message translates to:
  /// **'Paid to'**
  String get expensePaidTo;

  /// No description provided for @expenseNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get expenseNote;

  /// No description provided for @expenseSeeRepair.
  ///
  /// In en, this message translates to:
  /// **'See the repair'**
  String get expenseSeeRepair;

  /// No description provided for @expenseReceiptPhotos.
  ///
  /// In en, this message translates to:
  /// **'Receipt photos'**
  String get expenseReceiptPhotos;

  /// No description provided for @expenseNoReceipt.
  ///
  /// In en, this message translates to:
  /// **'No photo of the receipt.'**
  String get expenseNoReceipt;

  /// No description provided for @expenseGone.
  ///
  /// In en, this message translates to:
  /// **'This expense is no longer here.'**
  String get expenseGone;

  /// No description provided for @noExpensesYet.
  ///
  /// In en, this message translates to:
  /// **'No expenses yet'**
  String get noExpensesYet;

  /// No description provided for @noExpensesYetText.
  ///
  /// In en, this message translates to:
  /// **'Record what you pay for your buildings: repairs, wages, cleaning and more.'**
  String get noExpensesYetText;

  /// No description provided for @noExpensesFound.
  ///
  /// In en, this message translates to:
  /// **'No expenses for this choice'**
  String get noExpensesFound;

  /// No description provided for @reportCharged.
  ///
  /// In en, this message translates to:
  /// **'Charged'**
  String get reportCharged;

  /// No description provided for @reportChargedTotal.
  ///
  /// In en, this message translates to:
  /// **'Income charged'**
  String get reportChargedTotal;

  /// No description provided for @reportChargedNote.
  ///
  /// In en, this message translates to:
  /// **'Charges count on the day they were issued, less credits and reversals. Deposits are held, not earned: only deductions kept count. Amounts owed before the app are left out.'**
  String get reportChargedNote;

  /// No description provided for @reportDepositDeductions.
  ///
  /// In en, this message translates to:
  /// **'Deposit deductions kept'**
  String get reportDepositDeductions;

  /// No description provided for @reportMoneyInOut.
  ///
  /// In en, this message translates to:
  /// **'Money in and out'**
  String get reportMoneyInOut;

  /// No description provided for @reportReceived.
  ///
  /// In en, this message translates to:
  /// **'Received from tenants'**
  String get reportReceived;

  /// No description provided for @reportPaidOut.
  ///
  /// In en, this message translates to:
  /// **'Paid out'**
  String get reportPaidOut;

  /// No description provided for @reportNet.
  ///
  /// In en, this message translates to:
  /// **'Received less paid out'**
  String get reportNet;

  /// No description provided for @reportNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing charged in this period.'**
  String get reportNothing;

  /// No description provided for @statementTitle.
  ///
  /// In en, this message translates to:
  /// **'Statement'**
  String get statementTitle;

  /// No description provided for @statementText.
  ///
  /// In en, this message translates to:
  /// **'The same period and building as a PDF: each tenant\'s balance, the income, the money paid out and the net.'**
  String get statementText;

  /// No description provided for @statementOpen.
  ///
  /// In en, this message translates to:
  /// **'Open the statement'**
  String get statementOpen;

  /// No description provided for @statementShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get statementShare;

  /// Shown when the server no longer accepts this version of the app.
  ///
  /// In en, this message translates to:
  /// **'Update the app'**
  String get updateAppTitle;

  /// No description provided for @updateAppMessage.
  ///
  /// In en, this message translates to:
  /// **'This version of the app is too old to keep working. Update it from the store. What you changed without a connection stays on this phone and is sent after the update.'**
  String get updateAppMessage;

  /// No description provided for @updateAppOpenStore.
  ///
  /// In en, this message translates to:
  /// **'Open the store'**
  String get updateAppOpenStore;

  /// No description provided for @updateAppCheckAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get updateAppCheckAgain;

  /// No description provided for @navFailures.
  ///
  /// In en, this message translates to:
  /// **'Failures'**
  String get navFailures;

  /// No description provided for @navAppVersions.
  ///
  /// In en, this message translates to:
  /// **'App versions'**
  String get navAppVersions;

  /// No description provided for @navLandlordApprovals.
  ///
  /// In en, this message translates to:
  /// **'Landlord approvals'**
  String get navLandlordApprovals;

  /// No description provided for @navTeam.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get navTeam;

  /// Platform console texts (consoleXxx) are English only: the console is in English.
  ///
  /// In en, this message translates to:
  /// **'Platform console sign-in'**
  String get consoleSignInTitle;

  /// No description provided for @consoleSignInIntro.
  ///
  /// In en, this message translates to:
  /// **'Your phone number or email and your password. A code is then sent to the same phone or email.'**
  String get consoleSignInIntro;

  /// No description provided for @consolePhoneOrEmail.
  ///
  /// In en, this message translates to:
  /// **'Phone number or email'**
  String get consolePhoneOrEmail;

  /// No description provided for @consolePassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get consolePassword;

  /// No description provided for @consoleNoPasswordYet.
  ///
  /// In en, this message translates to:
  /// **'First sign-in, or a new password?'**
  String get consoleNoPasswordYet;

  /// No description provided for @consoleWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'The phone number, email or password is wrong.'**
  String get consoleWrongPassword;

  /// No description provided for @consoleTooManyTries.
  ///
  /// In en, this message translates to:
  /// **'Too many wrong passwords. Wait, then try again.'**
  String get consoleTooManyTries;

  /// No description provided for @consolePasswordSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a password'**
  String get consolePasswordSetupTitle;

  /// No description provided for @consolePasswordSetupIntro.
  ///
  /// In en, this message translates to:
  /// **'Your phone number or email. A code is sent to it if it belongs to a team member who has no password yet.'**
  String get consolePasswordSetupIntro;

  /// No description provided for @consolePasswordSetupCodeSent.
  ///
  /// In en, this message translates to:
  /// **'If {destination} belongs to a team member without a password, a 6-digit code was sent to it. Type it here with the password you choose.'**
  String consolePasswordSetupCodeSent(String destination);

  /// No description provided for @consoleNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get consoleNewPassword;

  /// No description provided for @consolePasswordAgain.
  ///
  /// In en, this message translates to:
  /// **'The same password again'**
  String get consolePasswordAgain;

  /// No description provided for @consolePasswordsDiffer.
  ///
  /// In en, this message translates to:
  /// **'The two passwords are different.'**
  String get consolePasswordsDiffer;

  /// No description provided for @consolePasswordRule.
  ///
  /// In en, this message translates to:
  /// **'At least {count} characters.'**
  String consolePasswordRule(int count);

  /// No description provided for @consoleChoosePassword.
  ///
  /// In en, this message translates to:
  /// **'Choose this password'**
  String get consoleChoosePassword;

  /// No description provided for @consoleCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get consoleCurrentPassword;

  /// No description provided for @consoleChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get consoleChangePassword;

  /// No description provided for @consolePasswordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed. Your other sessions have ended.'**
  String get consolePasswordChanged;

  /// No description provided for @consoleLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get consoleLoadMore;

  /// No description provided for @consoleAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get consoleAccount;

  /// No description provided for @consoleAccounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get consoleAccounts;

  /// No description provided for @consoleLandlords.
  ///
  /// In en, this message translates to:
  /// **'Landlords'**
  String get consoleLandlords;

  /// No description provided for @consoleOrganisations.
  ///
  /// In en, this message translates to:
  /// **'Organisations'**
  String get consoleOrganisations;

  /// No description provided for @consoleBuildings.
  ///
  /// In en, this message translates to:
  /// **'Buildings'**
  String get consoleBuildings;

  /// No description provided for @consoleUnits.
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get consoleUnits;

  /// No description provided for @consoleUnitsLet.
  ///
  /// In en, this message translates to:
  /// **'Units let'**
  String get consoleUnitsLet;

  /// No description provided for @consoleTenants.
  ///
  /// In en, this message translates to:
  /// **'Tenant records'**
  String get consoleTenants;

  /// No description provided for @consoleActivePeople.
  ///
  /// In en, this message translates to:
  /// **'People active (30 days)'**
  String get consoleActivePeople;

  /// No description provided for @consoleActiveRecently.
  ///
  /// In en, this message translates to:
  /// **'{today} today, {week} in the last 7 days'**
  String consoleActiveRecently(String today, String week);

  /// No description provided for @consoleGrowth.
  ///
  /// In en, this message translates to:
  /// **'Growth, month by month'**
  String get consoleGrowth;

  /// No description provided for @consoleGrowthShows.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get consoleGrowthShows;

  /// No description provided for @consoleSignUps.
  ///
  /// In en, this message translates to:
  /// **'Sign-ups'**
  String get consoleSignUps;

  /// No description provided for @consoleActiveCountedDaily.
  ///
  /// In en, this message translates to:
  /// **'People active are counted each night, from the first night the platform kept the count.'**
  String get consoleActiveCountedDaily;

  /// No description provided for @consolePlatformEarnings.
  ///
  /// In en, this message translates to:
  /// **'Platform earnings'**
  String get consolePlatformEarnings;

  /// No description provided for @consolePlatformFees.
  ///
  /// In en, this message translates to:
  /// **'Platform fees'**
  String get consolePlatformFees;

  /// No description provided for @consoleSubscriptions.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get consoleSubscriptions;

  /// No description provided for @consoleStartsWithPayments.
  ///
  /// In en, this message translates to:
  /// **'Starts with online payments'**
  String get consoleStartsWithPayments;

  /// No description provided for @consoleInAppPayments.
  ///
  /// In en, this message translates to:
  /// **'Payments made in the app'**
  String get consoleInAppPayments;

  /// No description provided for @consoleRentRecorded.
  ///
  /// In en, this message translates to:
  /// **'Rent recorded, month by month'**
  String get consoleRentRecorded;

  /// No description provided for @consoleNothingRecorded.
  ///
  /// In en, this message translates to:
  /// **'Nothing recorded'**
  String get consoleNothingRecorded;

  /// No description provided for @consoleLandlordsRecording.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 landlord recorded payments} other{{count} landlords recorded payments}}'**
  String consoleLandlordsRecording(int count);

  /// No description provided for @consoleErrorStatus.
  ///
  /// In en, this message translates to:
  /// **'Showing'**
  String get consoleErrorStatus;

  /// No description provided for @consoleErrorsOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get consoleErrorsOpen;

  /// No description provided for @consoleErrorsResolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get consoleErrorsResolved;

  /// No description provided for @consoleErrorSource.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get consoleErrorSource;

  /// No description provided for @consoleAllSources.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get consoleAllSources;

  /// No description provided for @consoleSourceServer.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get consoleSourceServer;

  /// No description provided for @consoleSourceAndroid.
  ///
  /// In en, this message translates to:
  /// **'Android'**
  String get consoleSourceAndroid;

  /// No description provided for @consoleSourceIos.
  ///
  /// In en, this message translates to:
  /// **'iOS'**
  String get consoleSourceIos;

  /// No description provided for @consoleSourceWeb.
  ///
  /// In en, this message translates to:
  /// **'Web console'**
  String get consoleSourceWeb;

  /// No description provided for @consoleNoOpenErrors.
  ///
  /// In en, this message translates to:
  /// **'No open errors'**
  String get consoleNoOpenErrors;

  /// No description provided for @consoleNoErrors.
  ///
  /// In en, this message translates to:
  /// **'No errors'**
  String get consoleNoErrors;

  /// No description provided for @consoleLastSeen.
  ///
  /// In en, this message translates to:
  /// **'Last seen {when}'**
  String consoleLastSeen(String when);

  /// No description provided for @consoleCameBack.
  ///
  /// In en, this message translates to:
  /// **'Came back'**
  String get consoleCameBack;

  /// No description provided for @consoleLatestOccurrences.
  ///
  /// In en, this message translates to:
  /// **'Latest occurrences'**
  String get consoleLatestOccurrences;

  /// No description provided for @consoleMarkResolved.
  ///
  /// In en, this message translates to:
  /// **'Mark resolved'**
  String get consoleMarkResolved;

  /// No description provided for @consoleReopen.
  ///
  /// In en, this message translates to:
  /// **'Open again'**
  String get consoleReopen;

  /// No description provided for @consoleWhere.
  ///
  /// In en, this message translates to:
  /// **'Where'**
  String get consoleWhere;

  /// No description provided for @consoleOccurrences.
  ///
  /// In en, this message translates to:
  /// **'Occurrences'**
  String get consoleOccurrences;

  /// No description provided for @consoleFirstSeen.
  ///
  /// In en, this message translates to:
  /// **'First seen'**
  String get consoleFirstSeen;

  /// No description provided for @consoleLastSeenLabel.
  ///
  /// In en, this message translates to:
  /// **'Last seen'**
  String get consoleLastSeenLabel;

  /// No description provided for @consoleResolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get consoleResolved;

  /// No description provided for @consoleRequestId.
  ///
  /// In en, this message translates to:
  /// **'Request {id}'**
  String consoleRequestId(String id);

  /// No description provided for @consoleRequestIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Request ID'**
  String get consoleRequestIdLabel;

  /// No description provided for @consolePeriod.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get consolePeriod;

  /// No description provided for @consoleLastDay.
  ///
  /// In en, this message translates to:
  /// **'Last 24 hours'**
  String get consoleLastDay;

  /// No description provided for @consoleLastWeek.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get consoleLastWeek;

  /// No description provided for @consoleRequests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get consoleRequests;

  /// No description provided for @consoleServerErrors.
  ///
  /// In en, this message translates to:
  /// **'Server errors'**
  String get consoleServerErrors;

  /// No description provided for @consoleDatabaseSize.
  ///
  /// In en, this message translates to:
  /// **'Database size'**
  String get consoleDatabaseSize;

  /// No description provided for @consoleDatabaseConnections.
  ///
  /// In en, this message translates to:
  /// **'Database connections'**
  String get consoleDatabaseConnections;

  /// No description provided for @consoleEndpoints.
  ///
  /// In en, this message translates to:
  /// **'Endpoints, where the most time went first'**
  String get consoleEndpoints;

  /// No description provided for @consoleEndpoint.
  ///
  /// In en, this message translates to:
  /// **'Endpoint'**
  String get consoleEndpoint;

  /// No description provided for @consoleAverage.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get consoleAverage;

  /// No description provided for @consoleMedian.
  ///
  /// In en, this message translates to:
  /// **'Median'**
  String get consoleMedian;

  /// No description provided for @consoleP95.
  ///
  /// In en, this message translates to:
  /// **'95%'**
  String get consoleP95;

  /// No description provided for @consoleSlowest.
  ///
  /// In en, this message translates to:
  /// **'Slowest'**
  String get consoleSlowest;

  /// No description provided for @consoleOverFiveSeconds.
  ///
  /// In en, this message translates to:
  /// **'over 5 s'**
  String get consoleOverFiveSeconds;

  /// No description provided for @consoleNoRequests.
  ///
  /// In en, this message translates to:
  /// **'No requests in this period.'**
  String get consoleNoRequests;

  /// No description provided for @consoleLargestTables.
  ///
  /// In en, this message translates to:
  /// **'Largest tables'**
  String get consoleLargestTables;

  /// No description provided for @consoleSlowRequests.
  ///
  /// In en, this message translates to:
  /// **'Slow requests'**
  String get consoleSlowRequests;

  /// No description provided for @consoleNoSlowRequests.
  ///
  /// In en, this message translates to:
  /// **'No slow requests'**
  String get consoleNoSlowRequests;

  /// No description provided for @consoleJobs.
  ///
  /// In en, this message translates to:
  /// **'Scheduled jobs'**
  String get consoleJobs;

  /// No description provided for @consoleLate.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get consoleLate;

  /// No description provided for @consoleFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get consoleFailed;

  /// No description provided for @consoleRunning.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get consoleRunning;

  /// No description provided for @consoleOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get consoleOk;

  /// No description provided for @consoleNeverRan.
  ///
  /// In en, this message translates to:
  /// **'Never ran'**
  String get consoleNeverRan;

  /// No description provided for @consoleLastStarted.
  ///
  /// In en, this message translates to:
  /// **'Last started {when}'**
  String consoleLastStarted(String when);

  /// No description provided for @consoleFailuresInARow.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Failed once} other{Failed {count} times in a row}}'**
  String consoleFailuresInARow(int count);

  /// No description provided for @consoleBackups.
  ///
  /// In en, this message translates to:
  /// **'Backups'**
  String get consoleBackups;

  /// No description provided for @consoleNoBackupRecorded.
  ///
  /// In en, this message translates to:
  /// **'No backup recorded yet.'**
  String get consoleNoBackupRecorded;

  /// No description provided for @consoleLastBackup.
  ///
  /// In en, this message translates to:
  /// **'Last backup'**
  String get consoleLastBackup;

  /// No description provided for @consoleBackupResult.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get consoleBackupResult;

  /// No description provided for @consoleSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get consoleSize;

  /// No description provided for @consoleNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get consoleNote;

  /// No description provided for @consoleUndeliveredNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications not delivered (last {days} days)'**
  String consoleUndeliveredNotifications(int days);

  /// No description provided for @consoleTooOldToSend.
  ///
  /// In en, this message translates to:
  /// **'Too old to send'**
  String get consoleTooOldToSend;

  /// No description provided for @consoleNoDevice.
  ///
  /// In en, this message translates to:
  /// **'No device'**
  String get consoleNoDevice;

  /// No description provided for @consoleRefusedChanges.
  ///
  /// In en, this message translates to:
  /// **'Refused offline changes'**
  String get consoleRefusedChanges;

  /// No description provided for @consoleSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get consoleSeeAll;

  /// No description provided for @consoleLast30Days.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get consoleLast30Days;

  /// No description provided for @consoleServer.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get consoleServer;

  /// No description provided for @consoleDiskFree.
  ///
  /// In en, this message translates to:
  /// **'Disk free'**
  String get consoleDiskFree;

  /// No description provided for @consoleMemoryAvailable.
  ///
  /// In en, this message translates to:
  /// **'Memory available'**
  String get consoleMemoryAvailable;

  /// No description provided for @consoleLoad.
  ///
  /// In en, this message translates to:
  /// **'Load (1, 5, 15 minutes)'**
  String get consoleLoad;

  /// No description provided for @consoleUptime.
  ///
  /// In en, this message translates to:
  /// **'Running for'**
  String get consoleUptime;

  /// No description provided for @consoleDaysHours.
  ///
  /// In en, this message translates to:
  /// **'{days} d {hours} h'**
  String consoleDaysHours(int days, int hours);

  /// No description provided for @consoleNotOnThisSystem.
  ///
  /// In en, this message translates to:
  /// **'Not available on this system'**
  String get consoleNotOnThisSystem;

  /// No description provided for @consoleNoRefusedChanges.
  ///
  /// In en, this message translates to:
  /// **'No refused changes'**
  String get consoleNoRefusedChanges;

  /// No description provided for @consoleTyped.
  ///
  /// In en, this message translates to:
  /// **'What {name} typed'**
  String consoleTyped(String name);

  /// No description provided for @consoleServerHad.
  ///
  /// In en, this message translates to:
  /// **'What the server had then'**
  String get consoleServerHad;

  /// No description provided for @consoleSetMinimum.
  ///
  /// In en, this message translates to:
  /// **'Set the minimum'**
  String get consoleSetMinimum;

  /// No description provided for @consoleMinimumVersion.
  ///
  /// In en, this message translates to:
  /// **'Minimum version'**
  String get consoleMinimumVersion;

  /// No description provided for @consoleMinimumSet.
  ///
  /// In en, this message translates to:
  /// **'{version}, since {day}'**
  String consoleMinimumSet(String version, String day);

  /// No description provided for @consoleNoMinimum.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get consoleNoMinimum;

  /// No description provided for @consoleNewestBuild.
  ///
  /// In en, this message translates to:
  /// **'Newest build in use'**
  String get consoleNewestBuild;

  /// No description provided for @consoleWeekOf.
  ///
  /// In en, this message translates to:
  /// **'Week of {day}'**
  String consoleWeekOf(String day);

  /// No description provided for @consoleDevices.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 device} other{{count} devices}}'**
  String consoleDevices(int count);

  /// No description provided for @consoleVersionsInUse.
  ///
  /// In en, this message translates to:
  /// **'Versions in use'**
  String get consoleVersionsInUse;

  /// No description provided for @consoleNotCountedYet.
  ///
  /// In en, this message translates to:
  /// **'Not counted yet: the count runs every Monday morning.'**
  String get consoleNotCountedYet;

  /// No description provided for @consoleVersionNotReported.
  ///
  /// In en, this message translates to:
  /// **'Version not reported yet'**
  String get consoleVersionNotReported;

  /// No description provided for @consoleMinimumFor.
  ///
  /// In en, this message translates to:
  /// **'Minimum version for {platform}'**
  String consoleMinimumFor(String platform);

  /// No description provided for @consoleMinimumWarning.
  ///
  /// In en, this message translates to:
  /// **'Apps older than this build stop working and ask to be updated. What their users changed offline stays on their phones until they update.'**
  String get consoleMinimumWarning;

  /// No description provided for @consoleBuildNumber.
  ///
  /// In en, this message translates to:
  /// **'Build number'**
  String get consoleBuildNumber;

  /// No description provided for @consoleNoBuildReported.
  ///
  /// In en, this message translates to:
  /// **'No device has reported its version yet.'**
  String get consoleNoBuildReported;

  /// No description provided for @consoleNewestBuildIs.
  ///
  /// In en, this message translates to:
  /// **'The newest build in use is {build}.'**
  String consoleNewestBuildIs(int build);

  /// No description provided for @consoleAboveNewest.
  ///
  /// In en, this message translates to:
  /// **'No device has reached this build yet: it would stop every phone.'**
  String get consoleAboveNewest;

  /// No description provided for @consoleVersionName.
  ///
  /// In en, this message translates to:
  /// **'Version name, as people see it'**
  String get consoleVersionName;

  /// No description provided for @consoleRemoveMinimum.
  ///
  /// In en, this message translates to:
  /// **'Remove the minimum'**
  String get consoleRemoveMinimum;

  /// No description provided for @consoleWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get consoleWaiting;

  /// No description provided for @consoleApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get consoleApproved;

  /// No description provided for @consoleRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get consoleRejected;

  /// No description provided for @consoleWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn'**
  String get consoleWithdrawn;

  /// No description provided for @consoleApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get consoleApprove;

  /// No description provided for @consoleReject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get consoleReject;

  /// No description provided for @consoleApproveTitle.
  ///
  /// In en, this message translates to:
  /// **'Approve {organisation}?'**
  String consoleApproveTitle(String organisation);

  /// No description provided for @consoleApproveMessage.
  ///
  /// In en, this message translates to:
  /// **'This creates the landlord\'s organisation and opens their landlord portal.'**
  String get consoleApproveMessage;

  /// No description provided for @consoleRejectTitle.
  ///
  /// In en, this message translates to:
  /// **'Reject {organisation}?'**
  String consoleRejectTitle(String organisation);

  /// No description provided for @consoleRejectReason.
  ///
  /// In en, this message translates to:
  /// **'Why (the applicant sees this)'**
  String get consoleRejectReason;

  /// No description provided for @consoleUnitsInArea.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 unit} other{{count} units}} in {area}'**
  String consoleUnitsInArea(int count, String area);

  /// No description provided for @consoleAskedOn.
  ///
  /// In en, this message translates to:
  /// **'Asked {when}'**
  String consoleAskedOn(String when);

  /// No description provided for @consoleRegisteredByTeam.
  ///
  /// In en, this message translates to:
  /// **'Registered by the platform team'**
  String get consoleRegisteredByTeam;

  /// No description provided for @consoleReviewed.
  ///
  /// In en, this message translates to:
  /// **'Reviewed {when} by {who}'**
  String consoleReviewed(String when, String who);

  /// No description provided for @consoleRegisterLandlord.
  ///
  /// In en, this message translates to:
  /// **'Register a landlord'**
  String get consoleRegisterLandlord;

  /// No description provided for @consoleShowing.
  ///
  /// In en, this message translates to:
  /// **'Showing'**
  String get consoleShowing;

  /// No description provided for @consoleNoneWaiting.
  ///
  /// In en, this message translates to:
  /// **'No request is waiting'**
  String get consoleNoneWaiting;

  /// No description provided for @consoleNoApplications.
  ///
  /// In en, this message translates to:
  /// **'No requests with this status'**
  String get consoleNoApplications;

  /// No description provided for @consoleRegisterIntro.
  ///
  /// In en, this message translates to:
  /// **'Registers the landlord and approves them at once. Their account is made when the phone number or email is new.'**
  String get consoleRegisterIntro;

  /// No description provided for @consoleFullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get consoleFullName;

  /// No description provided for @consoleOrganisationName.
  ///
  /// In en, this message translates to:
  /// **'Organisation name'**
  String get consoleOrganisationName;

  /// No description provided for @consoleUnitCount.
  ///
  /// In en, this message translates to:
  /// **'About how many units'**
  String get consoleUnitCount;

  /// No description provided for @consoleArea.
  ///
  /// In en, this message translates to:
  /// **'Where their properties are'**
  String get consoleArea;

  /// No description provided for @consoleRegister.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get consoleRegister;

  /// No description provided for @consoleSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get consoleSearchLabel;

  /// No description provided for @consoleSearchHelp.
  ///
  /// In en, this message translates to:
  /// **'People by name, or by their full phone number or email; buildings by name or address; payments by receipt number or reference; charges by number.'**
  String get consoleSearchHelp;

  /// No description provided for @consoleNothingFound.
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get consoleNothingFound;

  /// No description provided for @consolePeople.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get consolePeople;

  /// No description provided for @consolePayments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get consolePayments;

  /// No description provided for @consoleCharges.
  ///
  /// In en, this message translates to:
  /// **'Charges'**
  String get consoleCharges;

  /// No description provided for @consoleJoined.
  ///
  /// In en, this message translates to:
  /// **'Joined {day}'**
  String consoleJoined(String day);

  /// No description provided for @consoleDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get consoleDeleted;

  /// No description provided for @consoleSuspended.
  ///
  /// In en, this message translates to:
  /// **'Suspended'**
  String get consoleSuspended;

  /// No description provided for @consolePlatformTeam.
  ///
  /// In en, this message translates to:
  /// **'Platform team'**
  String get consolePlatformTeam;

  /// No description provided for @consoleReversed.
  ///
  /// In en, this message translates to:
  /// **'Reversed'**
  String get consoleReversed;

  /// No description provided for @consolePerson.
  ///
  /// In en, this message translates to:
  /// **'Person'**
  String get consolePerson;

  /// No description provided for @consoleShowContact.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get consoleShowContact;

  /// No description provided for @consoleAccountStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get consoleAccountStatus;

  /// No description provided for @consoleActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get consoleActive;

  /// No description provided for @consoleDeletionAsked.
  ///
  /// In en, this message translates to:
  /// **'Deletion asked on {day}'**
  String consoleDeletionAsked(String day);

  /// No description provided for @consoleJoinedLabel.
  ///
  /// In en, this message translates to:
  /// **'Joined'**
  String get consoleJoinedLabel;

  /// No description provided for @consoleLastSignIn.
  ///
  /// In en, this message translates to:
  /// **'Last sign-in'**
  String get consoleLastSignIn;

  /// No description provided for @consoleNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get consoleNever;

  /// No description provided for @consoleRoles.
  ///
  /// In en, this message translates to:
  /// **'Where they work or rent'**
  String get consoleRoles;

  /// No description provided for @consoleLandlordRequest.
  ///
  /// In en, this message translates to:
  /// **'Landlord request: {name}'**
  String consoleLandlordRequest(String name);

  /// No description provided for @consoleNoRoles.
  ///
  /// In en, this message translates to:
  /// **'Not a landlord, tenant or staff member.'**
  String get consoleNoRoles;

  /// No description provided for @consoleDevicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Signed-in devices'**
  String get consoleDevicesTitle;

  /// No description provided for @consoleLastUsed.
  ///
  /// In en, this message translates to:
  /// **'Last used {when}'**
  String consoleLastUsed(String when);

  /// No description provided for @consoleNoDevices.
  ///
  /// In en, this message translates to:
  /// **'No signed-in device.'**
  String get consoleNoDevices;

  /// No description provided for @consoleBuilding.
  ///
  /// In en, this message translates to:
  /// **'Building'**
  String get consoleBuilding;

  /// No description provided for @consoleAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get consoleAddress;

  /// No description provided for @consoleLandmark.
  ///
  /// In en, this message translates to:
  /// **'Landmark'**
  String get consoleLandmark;

  /// No description provided for @consoleExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get consoleExpenses;

  /// No description provided for @consoleNoneYet.
  ///
  /// In en, this message translates to:
  /// **'None yet'**
  String get consoleNoneYet;

  /// No description provided for @consoleLease.
  ///
  /// In en, this message translates to:
  /// **'Lease'**
  String get consoleLease;

  /// No description provided for @consoleOrganisation.
  ///
  /// In en, this message translates to:
  /// **'Organisation'**
  String get consoleOrganisation;

  /// No description provided for @consoleRent.
  ///
  /// In en, this message translates to:
  /// **'Rent'**
  String get consoleRent;

  /// No description provided for @consoleRentEvery.
  ///
  /// In en, this message translates to:
  /// **'{months, plural, =1{{amount} a month} other{{amount} every {months} months}}'**
  String consoleRentEvery(String amount, int months);

  /// No description provided for @consoleStarts.
  ///
  /// In en, this message translates to:
  /// **'Starts'**
  String get consoleStarts;

  /// No description provided for @consoleEnds.
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get consoleEnds;

  /// No description provided for @consoleDepositEntries.
  ///
  /// In en, this message translates to:
  /// **'Deposit entries'**
  String get consoleDepositEntries;

  /// No description provided for @consolePayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get consolePayment;

  /// No description provided for @consoleCharge.
  ///
  /// In en, this message translates to:
  /// **'Charge'**
  String get consoleCharge;

  /// No description provided for @consolePaidOn.
  ///
  /// In en, this message translates to:
  /// **'Paid on'**
  String get consolePaidOn;

  /// No description provided for @consoleDueOn.
  ///
  /// In en, this message translates to:
  /// **'Due on'**
  String get consoleDueOn;

  /// No description provided for @consoleOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get consoleOpen;

  /// No description provided for @consoleSince.
  ///
  /// In en, this message translates to:
  /// **'since {day}'**
  String consoleSince(String day);

  /// No description provided for @consoleReverse.
  ///
  /// In en, this message translates to:
  /// **'Reverse'**
  String get consoleReverse;

  /// No description provided for @consoleReverseTitle.
  ///
  /// In en, this message translates to:
  /// **'Reverse this record?'**
  String get consoleReverseTitle;

  /// No description provided for @consoleReverseReason.
  ///
  /// In en, this message translates to:
  /// **'Why (the people involved are told)'**
  String get consoleReverseReason;

  /// No description provided for @consoleReversedOn.
  ///
  /// In en, this message translates to:
  /// **'Reversed on {day}: {reason}'**
  String consoleReversedOn(String day, String reason);

  /// No description provided for @consoleAction.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get consoleAction;

  /// No description provided for @consoleAllActions.
  ///
  /// In en, this message translates to:
  /// **'All actions'**
  String get consoleAllActions;

  /// No description provided for @consoleOnOrAfter.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get consoleOnOrAfter;

  /// No description provided for @consoleOnOrBefore.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get consoleOnOrBefore;

  /// No description provided for @consoleNothingLogged.
  ///
  /// In en, this message translates to:
  /// **'Nothing logged'**
  String get consoleNothingLogged;

  /// No description provided for @consoleThePlatform.
  ///
  /// In en, this message translates to:
  /// **'The platform'**
  String get consoleThePlatform;

  /// No description provided for @consoleWhen.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get consoleWhen;

  /// No description provided for @consoleWho.
  ///
  /// In en, this message translates to:
  /// **'Who'**
  String get consoleWho;

  /// No description provided for @consoleRecord.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get consoleRecord;

  /// No description provided for @consoleAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get consoleAmount;

  /// No description provided for @consoleAddressIp.
  ///
  /// In en, this message translates to:
  /// **'Internet address'**
  String get consoleAddressIp;

  /// No description provided for @consoleOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get consoleOwner;

  /// No description provided for @consoleSupport.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get consoleSupport;

  /// No description provided for @consoleFoundingOwner.
  ///
  /// In en, this message translates to:
  /// **'Founding owner'**
  String get consoleFoundingOwner;

  /// No description provided for @consoleNoPasswordYetShort.
  ///
  /// In en, this message translates to:
  /// **'No password yet'**
  String get consoleNoPasswordYetShort;

  /// No description provided for @consoleLastSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Last signed in {when}'**
  String consoleLastSignedIn(String when);

  /// No description provided for @consoleNeverSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Never signed in'**
  String get consoleNeverSignedIn;

  /// No description provided for @consoleAddMember.
  ///
  /// In en, this message translates to:
  /// **'Add a member'**
  String get consoleAddMember;

  /// No description provided for @consoleAddMemberIntro.
  ///
  /// In en, this message translates to:
  /// **'They sign in with this phone number or email: at their first sign-in, a code proves it is theirs and they choose a password. An account that works in or rents from an organisation cannot join the team.'**
  String get consoleAddMemberIntro;

  /// No description provided for @consoleRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get consoleRole;

  /// No description provided for @consoleOwnerCan.
  ///
  /// In en, this message translates to:
  /// **'Owners do everything, including reversing money records and setting the minimum app version.'**
  String get consoleOwnerCan;

  /// No description provided for @consoleSupportCan.
  ///
  /// In en, this message translates to:
  /// **'Support members see every page, approve landlords, resolve errors and show contacts, but cannot reverse money records or set the minimum app version.'**
  String get consoleSupportCan;

  /// No description provided for @consoleMakeOwner.
  ///
  /// In en, this message translates to:
  /// **'Make an owner'**
  String get consoleMakeOwner;

  /// No description provided for @consoleMakeSupport.
  ///
  /// In en, this message translates to:
  /// **'Make support'**
  String get consoleMakeSupport;

  /// No description provided for @consoleResetSignIn.
  ///
  /// In en, this message translates to:
  /// **'Reset sign-in'**
  String get consoleResetSignIn;

  /// No description provided for @consoleResetSignInMessage.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s sessions end, and a new password is chosen at the next sign-in, after a code.'**
  String consoleResetSignInMessage(String name);

  /// No description provided for @consoleRemoveFromTeam.
  ///
  /// In en, this message translates to:
  /// **'Remove from the team'**
  String get consoleRemoveFromTeam;

  /// No description provided for @consoleRemoveMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} can no longer sign in to the console. The account itself stays.'**
  String consoleRemoveMessage(String name);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr', 'rw'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
    case 'rw':
      return AppLocalizationsRw();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
