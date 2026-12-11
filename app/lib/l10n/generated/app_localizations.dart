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

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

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

  /// No description provided for @navMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get navMore;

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

  /// Repair requests from tenants.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get navRequests;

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

  /// No description provided for @navMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get navMaintenance;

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

  /// No description provided for @navUsers.
  ///
  /// In en, this message translates to:
  /// **'Users and organisations'**
  String get navUsers;

  /// No description provided for @navIdentityReviews.
  ///
  /// In en, this message translates to:
  /// **'Identity reviews'**
  String get navIdentityReviews;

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

  /// No description provided for @accountMenu.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountMenu;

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

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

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

  /// No description provided for @coordinatesLabel.
  ///
  /// In en, this message translates to:
  /// **'Coordinates'**
  String get coordinatesLabel;

  /// No description provided for @coordinatesHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. -1.944100, 30.061900'**
  String get coordinatesHint;

  /// No description provided for @coordinatesHelp.
  ///
  /// In en, this message translates to:
  /// **'In Google Maps, touch and hold the place, then copy the numbers shown.'**
  String get coordinatesHelp;

  /// No description provided for @coordinatesInvalid.
  ///
  /// In en, this message translates to:
  /// **'These are not coordinates. Copy the numbers, latitude first.'**
  String get coordinatesInvalid;

  /// No description provided for @shortLinkNotSupported.
  ///
  /// In en, this message translates to:
  /// **'Short links don\'t contain the coordinates. Copy the numbers instead.'**
  String get shortLinkNotSupported;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Use these'**
  String get apply;

  /// No description provided for @findPlace.
  ///
  /// In en, this message translates to:
  /// **'Find'**
  String get findPlace;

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
