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

  @override
  String get appearanceTitle => 'Appearance';

  @override
  String get themeSystem => 'Same as phone';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get rentPaid => 'Paid';

  @override
  String get rentPartial => 'Partly paid';

  @override
  String get rentLate => 'Late';

  @override
  String get rentVacant => 'Vacant';

  @override
  String get cancel => 'Cancel';

  @override
  String get datePick => 'Pick a date';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get consoleTitle => 'Platform console';

  @override
  String get navHome => 'Home';

  @override
  String get navProperties => 'Properties';

  @override
  String get navTenants => 'Tenants';

  @override
  String get navMoney => 'Money';

  @override
  String get navMore => 'More';

  @override
  String get navPayments => 'Payments';

  @override
  String get navLease => 'Lease';

  @override
  String get navRequests => 'Requests';

  @override
  String get navTasks => 'Tasks';

  @override
  String get navBuildings => 'Buildings';

  @override
  String get navMaintenance => 'Maintenance';

  @override
  String get navStaff => 'Staff';

  @override
  String get navReports => 'Reports';

  @override
  String get navOverview => 'Overview';

  @override
  String get navEarnings => 'Earnings';

  @override
  String get navErrors => 'Errors';

  @override
  String get navPerformance => 'Performance';

  @override
  String get navUsers => 'Users and organisations';

  @override
  String get navIdentityReviews => 'Identity reviews';

  @override
  String get navAuditLog => 'Audit log';

  @override
  String get navSupportSearch => 'Support search';

  @override
  String get signInTitle => 'Sign in';

  @override
  String get signInIntro =>
      'Enter your phone number. We\'ll send you a code to sign in or to create your account.';

  @override
  String get signInIntroEmail =>
      'Enter your email. We\'ll send you a code to sign in or to create your account.';

  @override
  String get phoneLabel => 'Phone number';

  @override
  String get emailLabel => 'Email';

  @override
  String get useEmailInstead => 'Use email instead';

  @override
  String get usePhoneInstead => 'Use phone number instead';

  @override
  String get sendCode => 'Send code';

  @override
  String get codeTitle => 'Enter the code';

  @override
  String codeSentTo(String destination) {
    return 'We sent a 6-digit code to $destination.';
  }

  @override
  String get codeLabel => '6-digit code';

  @override
  String get resendCode => 'Send a new code';

  @override
  String resendIn(String time) {
    return 'New code in $time';
  }

  @override
  String get errorInvalidCode => 'This code is wrong or has expired.';

  @override
  String get errorTooManyCodes =>
      'Too many tries. Wait a little and try again.';

  @override
  String get errorCountryNotSupported =>
      'Codes can\'t be sent to this country yet. Use your email.';

  @override
  String get errorInvalidPhone =>
      'Enter a valid mobile number, e.g. 0788 123 456.';

  @override
  String get errorInvalidEmail => 'Enter a valid email address.';

  @override
  String get errorSomethingWrong => 'Something went wrong. Try again.';

  @override
  String get accountSuspended => 'This account is suspended. Contact support.';

  @override
  String get fieldRequired => 'Fill in this field.';

  @override
  String get welcomeTitle => 'Welcome';

  @override
  String get yourNameLabel => 'Your name';

  @override
  String get welcomeChoose => 'How will you use the app?';

  @override
  String get roleLandlordTitle => 'I own or manage property';

  @override
  String get roleLandlordText =>
      'Manage buildings, tenants and rent. We review each landlord before the portal opens.';

  @override
  String get roleTenantTitle => 'I rent a place';

  @override
  String get roleTenantText =>
      'Ask your landlord to accept you, then follow your rent and requests.';

  @override
  String get landlordRequestTitle => 'Request landlord access';

  @override
  String get organisationNameLabel => 'Business or property name';

  @override
  String get unitCountLabel => 'About how many units?';

  @override
  String get unitCountInvalid => 'Enter a number of 1 or more.';

  @override
  String get areaLabel => 'Where are your properties?';

  @override
  String get areaHint => 'e.g. Kicukiro, Kigali';

  @override
  String get sendRequest => 'Send request';

  @override
  String get requestReviewTitle => 'Your request is being reviewed';

  @override
  String get requestReviewText =>
      'We check every landlord before opening the portal. Come back later or check again.';

  @override
  String get requestRejectedTitle => 'Your request was not approved';

  @override
  String requestRejectedReason(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get requestAgain => 'Send a new request';

  @override
  String get checkAgain => 'Check again';

  @override
  String get tenantRequestTitle => 'Join your landlord';

  @override
  String get tenantRequestIntro =>
      'Enter your landlord\'s phone number or email. Ask them for it if you don\'t have it.';

  @override
  String get landlordContactLabel => 'Landlord\'s phone or email';

  @override
  String get findLandlord => 'Find landlord';

  @override
  String get landlordNotFound =>
      'No landlord uses this phone number or email yet. Ask them to join.';

  @override
  String get chooseOrganisation => 'Who do you rent from?';

  @override
  String get tenantMessageLabel => 'Which place do you rent? (optional)';

  @override
  String get tenantMessageHint => 'e.g. Flat 3, second floor';

  @override
  String get alreadyAsked => 'You already asked this landlord.';

  @override
  String get myRequestsTitle => 'Your requests';

  @override
  String tenantRequestWaiting(String name) {
    return 'Waiting for $name to answer';
  }

  @override
  String tenantRequestDeclined(String name) {
    return '$name declined your request';
  }

  @override
  String get withdrawRequest => 'Withdraw';

  @override
  String get accountMenu => 'Account';

  @override
  String get switchRoleTitle => 'Your roles';

  @override
  String get roleOwner => 'Owner';

  @override
  String get roleManager => 'Manager';

  @override
  String get roleStaff => 'Staff';

  @override
  String get roleTenant => 'Tenant';

  @override
  String get profileTitle => 'Profile';

  @override
  String get save => 'Save';

  @override
  String get change => 'Change';

  @override
  String get add => 'Add';

  @override
  String get notSet => 'Not set';

  @override
  String get devicesTitle => 'Signed-in devices';

  @override
  String get thisDevice => 'This device';

  @override
  String lastActive(String date) {
    return 'Last active $date';
  }

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutUnsentTitle => 'Some changes aren\'t sent yet';

  @override
  String signOutUnsentText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes are',
      one: '1 change is',
    );
    return '$_temp0 still only on this phone. Wait for them to sync, or sign out now: they stay on this phone, hidden from other accounts, and are sent the next time you sign in here. Until then they are not encrypted.';
  }

  @override
  String get waitForSync => 'Wait';

  @override
  String get signOutAnyway => 'Sign out anyway';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountText =>
      'You will be signed out on every device. Your account is erased after 30 days; signing in again before then cancels it. Payment records stay, without your name.';

  @override
  String get deleteAccountConfirm => 'Delete';

  @override
  String get transferOwnershipFirst =>
      'Give the owner role to someone else first.';

  @override
  String get contactInUse => 'Another account already uses this.';

  @override
  String get tenantRequestsIncomingTitle => 'Requests to join';

  @override
  String get noTenantRequests => 'No requests waiting';

  @override
  String get noTenantRequestsText =>
      'When someone who rents from you asks to join, their request appears here.';

  @override
  String get accept => 'Accept';

  @override
  String get decline => 'Decline';

  @override
  String get alreadyMember => 'You already belong to this organisation.';

  @override
  String waitBeforeRetry(String time) {
    return 'You can try again in $time.';
  }
}
