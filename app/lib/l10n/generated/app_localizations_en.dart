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

  @override
  String get addBuilding => 'Add building';

  @override
  String get editBuilding => 'Edit building';

  @override
  String get buildingName => 'Building name';

  @override
  String get buildingNameHint => 'e.g. Kimironko Heights';

  @override
  String get buildingAddress => 'Address or building name';

  @override
  String get buildingAddressHint => 'e.g. KG 7 Ave, or CHIC building';

  @override
  String get buildingLandmark => 'Landmark (optional)';

  @override
  String get buildingLandmarkHint => 'e.g. Blue gate behind the market';

  @override
  String get locationNeeded =>
      'Give an address or building name, or set the place on the map.';

  @override
  String get noBuildings => 'No buildings yet';

  @override
  String get noBuildingsText =>
      'Add your first building, then its floors and units.';

  @override
  String get noBuildingsStaffText =>
      'Buildings added by the owner or a manager appear here.';

  @override
  String unitCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count units',
      one: '1 unit',
      zero: 'No units',
    );
    return '$_temp0';
  }

  @override
  String get showArchived => 'Show archived';

  @override
  String get archived => 'Archived';

  @override
  String get archive => 'Archive';

  @override
  String get restore => 'Restore';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get moreActions => 'More actions';

  @override
  String get buildingGone => 'This building is no longer here.';

  @override
  String get unitGone => 'This unit is no longer here.';

  @override
  String get archiveBuildingTitle => 'Archive this building?';

  @override
  String get archiveUnitTitle => 'Archive this unit?';

  @override
  String get archiveText =>
      'Hidden from lists, with its history kept. You can restore it at any time.';

  @override
  String get deleteBuildingTitle => 'Delete this building?';

  @override
  String deleteBuildingText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'It is erased for everyone, with its $count units.',
      one: 'It is erased for everyone, with its unit.',
      zero: 'It is erased for everyone.',
    );
    return '$_temp0 This cannot be undone.';
  }

  @override
  String get deleteUnitTitle => 'Delete this unit?';

  @override
  String get deleteUnitText =>
      'It is erased for everyone. This cannot be undone.';

  @override
  String get locationTitle => 'Location';

  @override
  String get setLocation => 'Set on the map';

  @override
  String get noMapLocation => 'Not on the map yet';

  @override
  String get openInGoogleMaps => 'Open in Google Maps';

  @override
  String get openMapsFailed => 'No app could open the map.';

  @override
  String get useMyLocation => 'Use my current location';

  @override
  String get locationTurnedOff => 'Location is turned off on this phone.';

  @override
  String get locationDenied => 'The app may not use your location.';

  @override
  String get locationUnavailable =>
      'Your location could not be found. Try outside, or paste the coordinates.';

  @override
  String get openSettings => 'Open settings';

  @override
  String get coordinatesLabel => 'Coordinates';

  @override
  String get coordinatesHint => 'e.g. -1.944100, 30.061900';

  @override
  String get coordinatesHelp =>
      'In Google Maps, touch and hold the place, then copy the numbers shown.';

  @override
  String get coordinatesInvalid =>
      'These are not coordinates. Copy the numbers, latitude first.';

  @override
  String get shortLinkNotSupported =>
      'Short links don\'t contain the coordinates. Copy the numbers instead.';

  @override
  String get apply => 'Use these';

  @override
  String get findPlace => 'Find';

  @override
  String get findNoResults =>
      'Nothing found. Try another name, or move the map.';

  @override
  String get moveMapHint => 'Move the map to put the pin on the place.';

  @override
  String get removeLocation => 'Remove from the map';

  @override
  String get done => 'Done';

  @override
  String get mapLabel => 'Map of the location';

  @override
  String get floorsTitle => 'Floors';

  @override
  String get addFloor => 'Add floor';

  @override
  String get editFloor => 'Edit floor';

  @override
  String get floorName => 'Floor name';

  @override
  String get floorNameHint => 'e.g. Ground floor';

  @override
  String get floorLevel => 'Level';

  @override
  String get floorLevelHelp =>
      '0 for the ground floor, 1 for the first floor, -1 for a basement.';

  @override
  String get noFloors =>
      'Floors are optional. Add them if your units are spread over several levels.';

  @override
  String get noFloor => 'No floor';

  @override
  String get floorLabel => 'Floor';

  @override
  String get unitsTitle => 'Units';

  @override
  String get addUnit => 'Add unit';

  @override
  String get editUnit => 'Edit unit';

  @override
  String get unitName => 'Unit name or number';

  @override
  String get unitNameHint => 'e.g. A3 or Shop 2';

  @override
  String get unitType => 'Type';

  @override
  String get noUnits =>
      'No units yet. Add the flats, rooms, shops or spaces you let.';

  @override
  String get unitTypeApartment => 'Apartment';

  @override
  String get unitTypeHouse => 'House';

  @override
  String get unitTypeRoom => 'Room';

  @override
  String get unitTypeOffice => 'Office';

  @override
  String get unitTypeShop => 'Shop';

  @override
  String get unitTypeMarketStall => 'Market stall';

  @override
  String get unitTypeWarehouse => 'Warehouse';

  @override
  String get unitTypeParkingSpace => 'Parking space';

  @override
  String get categoryResidential => 'Residential';

  @override
  String get categoryCommercial => 'Commercial';

  @override
  String get categoryEither => 'Residential or commercial';

  @override
  String get sizeLabel => 'Size (m²)';

  @override
  String get sizeRequired =>
      'Enter the size: this type of unit is let by its size.';

  @override
  String get sizeInvalid => 'Enter a size, e.g. 45 or 45.5.';

  @override
  String get bedrooms => 'Bedrooms';

  @override
  String get bathrooms => 'Bathrooms';

  @override
  String get furnished => 'Furnished';

  @override
  String get privateBathroom => 'Private bathroom';

  @override
  String get streetFacing => 'Faces the street';

  @override
  String get covered => 'Covered';

  @override
  String get notesLabel => 'Notes (optional)';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get numberInvalid => 'Enter a whole number.';

  @override
  String get photosTitle => 'Photos';

  @override
  String get photosOptional =>
      'Optional: add photos if you want, for example to show the place later.';

  @override
  String get addPhoto => 'Add photo';

  @override
  String get takePhoto => 'Take a photo';

  @override
  String get choosePhoto => 'Choose from the gallery';

  @override
  String get photoNeedsConnection =>
      'Adding or removing photos needs a connection.';

  @override
  String get photoUploading => 'Sending the photo…';

  @override
  String get deletePhotoTitle => 'Delete this photo?';

  @override
  String photoLabel(int number) {
    return 'Photo $number';
  }

  @override
  String get photoUnavailable => 'Photo not available offline';

  @override
  String get floorLevelTaken =>
      'This building already has a floor at this level.';

  @override
  String get unitNameTaken =>
      'This building already has a unit with this name.';

  @override
  String get cannotBeUndone => 'This cannot be undone.';

  @override
  String get unitCategory => 'Category';

  @override
  String get unitDetailsTitle => 'Details';

  @override
  String get deleteFloorTitle => 'Delete this floor?';

  @override
  String get deleteFloorText =>
      'Its units stay in the building, without a floor.';
}
