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
  String get serverUnreachable => 'Can\'t reach the server.';

  @override
  String get retry => 'Retry';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAccount => 'Account';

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
  String get navPayments => 'Payments';

  @override
  String get navLease => 'Lease';

  @override
  String get navTasks => 'Tasks';

  @override
  String get navBuildings => 'Buildings';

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
  String get coordinatesHelp =>
      'In Google Maps, touch and hold the place, then copy the numbers shown.';

  @override
  String get shortLinkNotSupported =>
      'Short links don\'t contain the coordinates. Copy the numbers instead.';

  @override
  String get findPlace => 'Find';

  @override
  String get findPlaceLabel => 'Address, building name or coordinates';

  @override
  String get findPlaceHint =>
      'e.g. KG 7 Ave, CHIC building, or -1.944100, 30.061900';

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

  @override
  String get needsAttention => 'Needs attention';

  @override
  String reminderEndsIn(int days, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Lease ends in $days days, on $date',
      one: 'Lease ends tomorrow, on $date',
    );
    return '$_temp0';
  }

  @override
  String get reminderEndsToday => 'Lease ends today';

  @override
  String reminderEnded(int days, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'The end date passed $days days ago ($date): end or change the lease.',
      one: 'The end date passed yesterday ($date): end or change the lease.',
    );
    return '$_temp0';
  }

  @override
  String reminderNoticeIn(int days, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Last day to give notice in $days days, on $date',
      one: 'Last day to give notice is tomorrow, $date',
    );
    return '$_temp0';
  }

  @override
  String get reminderNoticeToday => 'Today is the last day to give notice';

  @override
  String seeAll(int count) {
    return 'See all ($count)';
  }

  @override
  String get noTenants => 'No tenants yet';

  @override
  String get noTenantsText =>
      'Add the people who rent from you. They don\'t need the app; you can invite them to it later.';

  @override
  String get addTenant => 'Add tenant';

  @override
  String get editTenant => 'Edit tenant';

  @override
  String get tenantName => 'Full name';

  @override
  String get tenantPhone => 'Phone number (optional)';

  @override
  String get tenantEmail => 'Email (optional)';

  @override
  String get tenantContactHelp =>
      'With a phone number or email, they can join the app later.';

  @override
  String get tenantContactInUse => 'Another tenant already has this.';

  @override
  String get noActiveLease => 'No active lease';

  @override
  String get usesTheApp => 'Uses the app';

  @override
  String get notInTheApp => 'Not in the app yet';

  @override
  String get tenantGone => 'This tenant is no longer here.';

  @override
  String get contactTitle => 'Contact';

  @override
  String get leasesTitle => 'Leases';

  @override
  String get noLeases => 'No lease yet.';

  @override
  String leaseActiveSince(String date) {
    return 'Since $date';
  }

  @override
  String leaseEndedOn(String start, String end) {
    return '$start to $end';
  }

  @override
  String get archiveTenantTitle => 'Archive this tenant?';

  @override
  String get deleteTenantTitle => 'Delete this tenant?';

  @override
  String get deleteTenantText =>
      'They are erased for everyone. This cannot be undone.';

  @override
  String get inviteToApp => 'Invite to the app';

  @override
  String inviteTitle(String name) {
    return 'Invite $name to the app';
  }

  @override
  String inviteValidUntil(String date) {
    return 'Works once, until $date.';
  }

  @override
  String inviteHowTo(String choice) {
    return 'Give them this code. In the app, they choose “$choice” and type it. A new code replaces this one.';
  }

  @override
  String get copyCode => 'Copy the code';

  @override
  String get codeCopied => 'Code copied';

  @override
  String get sameContact => 'Same phone or email';

  @override
  String linkRequestTitle(String name) {
    return 'Who is $name?';
  }

  @override
  String get linkRequestText =>
      'If you already added them as a tenant, choose their record so their leases show in their app.';

  @override
  String get newTenantRecord => 'A new tenant';

  @override
  String get unitTenancyTitle => 'Tenant';

  @override
  String get addLease => 'Add lease';

  @override
  String get editLease => 'Edit lease';

  @override
  String get leaseTitle => 'Lease';

  @override
  String get leaseGone => 'This lease is no longer here.';

  @override
  String get leaseUnit => 'Unit';

  @override
  String get leaseTenant => 'Tenant';

  @override
  String get leaseStart => 'Start date';

  @override
  String get leaseEnd => 'End date';

  @override
  String get leaseEndOptional => 'End date (optional)';

  @override
  String get leaseNoEnd => 'No end date';

  @override
  String get leaseRent => 'Rent';

  @override
  String get leasePeriod => 'Rent paid';

  @override
  String get rentPeriodMonthly => 'Every month';

  @override
  String get rentPeriodQuarterly => 'Every 3 months';

  @override
  String get rentPeriodHalfYearly => 'Every 6 months';

  @override
  String get rentPeriodYearly => 'Every year';

  @override
  String get leaseDueDay => 'Rent due day';

  @override
  String dueDayValue(int day) {
    return 'Day $day';
  }

  @override
  String get dueDayHelp => 'Up to the 28th, so the day exists in every month.';

  @override
  String get leaseDeposit => 'Deposit';

  @override
  String get leaseDepositOptional => 'Deposit (optional)';

  @override
  String get leaseNoDeposit => 'None';

  @override
  String get leaseNotice => 'Notice';

  @override
  String get leaseNoticeOptional => 'Notice in days (optional)';

  @override
  String get noticeHelp =>
      'How long before leaving either side must say so. Reminders use it.';

  @override
  String noticeDaysValue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get amountInvalid => 'Enter an amount above zero, e.g. 150000.';

  @override
  String get leaseStartNeeded => 'Enter the start date.';

  @override
  String get leaseEndAfterStart => 'The end date must be after the start date.';

  @override
  String get noFreeUnits => 'No free unit. Add a unit or end a lease first.';

  @override
  String get noTenantsToChoose => 'No tenant yet. Add one first.';

  @override
  String get changeAsksConfirmation =>
      'The tenant confirmed this lease. Changing a date or an amount asks them to confirm it again.';

  @override
  String get readFromDocument => 'Read from a document';

  @override
  String get readingLease => 'Reading the document…';

  @override
  String get readFromDocumentHelp =>
      'The phone reads a PDF or photos of the lease, without the internet, and suggests what it finds.';

  @override
  String get choosePdf => 'Choose a PDF';

  @override
  String get choosePhotos => 'Choose photos from the gallery';

  @override
  String get foundInLeaseTitle => 'Found in the lease';

  @override
  String get foundInLeaseText =>
      'Check each value against the lease. Untick what is wrong; you can still change everything afterwards.';

  @override
  String get useTheseValues => 'Use these values';

  @override
  String get nothingFoundInLease =>
      'No terms were found in this document. Fill them in yourself.';

  @override
  String get leaseReadFailed =>
      'The document could not be read. Fill in the terms yourself.';

  @override
  String get leaseActive => 'Active';

  @override
  String leaseEndedBadge(String date) {
    return 'Ended on $date';
  }

  @override
  String get confirmedByTenant => 'Confirmed by the tenant';

  @override
  String get notConfirmedYet => 'Not confirmed by the tenant yet';

  @override
  String get leaseTermsTitle => 'Terms';

  @override
  String get endLease => 'End lease';

  @override
  String get endLeaseOn => 'Last day of the lease';

  @override
  String get endLeaseTitle => 'End this lease?';

  @override
  String endLeaseText(String date) {
    return 'The lease ends on $date. It stays in the tenant\'s history, and the unit becomes free.';
  }

  @override
  String get deleteLeaseTitle => 'Delete this lease?';

  @override
  String get leaseHasEnded => 'This lease has ended.';

  @override
  String get depositTitle => 'Deposit';

  @override
  String get depositHeld => 'Held now';

  @override
  String depositHeldNow(String amount) {
    return 'Held now: $amount';
  }

  @override
  String get recordDeposit => 'Record deposit';

  @override
  String get depositKind => 'What happened';

  @override
  String get depositReceived => 'Received';

  @override
  String get depositDeduction => 'Kept (deduction)';

  @override
  String get depositRefund => 'Refunded';

  @override
  String get depositAmount => 'Amount';

  @override
  String get depositDate => 'Date';

  @override
  String get depositReason => 'Why it is kept';

  @override
  String get depositReasonOptional => 'Note (optional)';

  @override
  String get depositReasonNeeded => 'Say why this amount is kept.';

  @override
  String get depositReversal => 'Reversal';

  @override
  String get depositReverse => 'Reverse';

  @override
  String get depositReverseTitle => 'Reverse this entry?';

  @override
  String depositReverseText(String amount) {
    return 'This records a reversal of $amount, dated today. The entry stays, marked as reversed. After 7 days, only the platform team can reverse an entry.';
  }

  @override
  String get depositReverseReason => 'Why it is reversed';

  @override
  String get depositReverseReasonNeeded => 'Say why this entry is reversed.';

  @override
  String get depositReversed => 'Reversed';

  @override
  String depositReversedOn(String date, String reason) {
    return 'Reversed on $date: $reason';
  }

  @override
  String get depositReverseAskPlatform =>
      'To reverse it now, ask the platform team.';

  @override
  String get moreThanHeld => 'This is more than the deposit held.';

  @override
  String get documentsTitle => 'Documents';

  @override
  String get noDocument => 'No document attached';

  @override
  String get addDocument => 'Add document';

  @override
  String get documentPdf => 'Lease (PDF)';

  @override
  String documentPhoto(int number) {
    return 'Photo $number';
  }

  @override
  String documentPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages',
      one: '1 page',
    );
    return '$_temp0';
  }

  @override
  String get documentNeedsConnection =>
      'Adding or removing documents needs a connection.';

  @override
  String get deleteDocumentTitle => 'Delete this document?';

  @override
  String get documentInvalid =>
      'This file cannot be added. Send a plain PDF, or a JPEG, PNG or WebP photo.';

  @override
  String get documentTooLarge =>
      'This PDF is too large: up to 15 MB and 30 pages.';

  @override
  String get pdfEncrypted => 'Send the PDF without its password.';

  @override
  String get tooManyDocuments => 'A lease can have at most 20 documents.';

  @override
  String get notSyncedYet =>
      'This is not on the server yet. Wait for the phone to sync, then try again.';

  @override
  String get tenantAlreadyLinked => 'This tenant already uses the app.';

  @override
  String get alreadyTenant =>
      'This person is already a tenant of this landlord.';

  @override
  String get tenantContactTaken =>
      'One of your tenant records already has this person\'s phone or email. Choose that record instead.';

  @override
  String get invitationCodeChoice => 'I have an invitation code';

  @override
  String get invitationCodeChoiceText =>
      'Your landlord gave you a code: join them straight away.';

  @override
  String get invitationCodeTitle => 'Join with a code';

  @override
  String get invitationCodeIntro =>
      'Type the code your landlord gave you. It works once, for 7 days.';

  @override
  String get invitationCodeLabel => 'Invitation code';

  @override
  String get invitationCodeLength => 'The code has 8 letters and digits.';

  @override
  String get joinLandlord => 'Join';

  @override
  String get invitationInvalid =>
      'This code does not work. Check it, or ask your landlord for a new one.';

  @override
  String get invitationTooManyTries =>
      'Too many wrong codes. Try again in an hour.';

  @override
  String get noLeaseYet => 'No lease yet';

  @override
  String get noLeaseYetText =>
      'When your landlord adds your lease, you can read and confirm it here.';

  @override
  String get youConfirmed => 'You confirmed this lease';

  @override
  String get pleaseConfirm => 'Please read and confirm';

  @override
  String get confirmLease => 'Confirm the lease';

  @override
  String get confirmLeaseTitle => 'Confirm this lease?';

  @override
  String confirmLeaseText(String landlord) {
    return 'You confirm that these terms and documents are the ones you agreed with $landlord.';
  }

  @override
  String get placeTitle => 'Place';

  @override
  String get landlord => 'Landlord';

  @override
  String get landmark => 'Landmark';

  @override
  String get chargeRent => 'Rent';

  @override
  String get chargeServiceCharge => 'Service charge';

  @override
  String get chargeUtilities => 'Utilities';

  @override
  String get chargeLateFee => 'Late fee';

  @override
  String get chargeOther => 'Other';

  @override
  String get chargeOpeningBalance => 'Owed before';

  @override
  String get chargeCredit => 'Days given back';

  @override
  String get paymentCash => 'Cash';

  @override
  String get paymentBank => 'Bank';

  @override
  String get paymentMobileMoney => 'Mobile money';

  @override
  String get reversedBadge => 'Reversed';

  @override
  String get unpaidBadge => 'Unpaid';

  @override
  String get reverseInvoiceTitle => 'Reverse this charge?';

  @override
  String get reversePaymentTitle => 'Reverse this payment?';

  @override
  String billingReverseText(String amount) {
    return 'This records a reversal of $amount, dated today. The record stays, marked as reversed. After 7 days, only the platform team can reverse it.';
  }

  @override
  String get billingReverseReasonNeeded => 'Say why this is reversed.';

  @override
  String get recordPayment => 'Record payment';

  @override
  String get paymentAmount => 'Amount paid';

  @override
  String stillOwedNow(String amount) {
    return 'Still owed now: $amount';
  }

  @override
  String get paidOn => 'Paid on';

  @override
  String get paidOnFuture => 'This date has not come yet.';

  @override
  String get paidBy => 'Paid by';

  @override
  String get paymentMethodNeeded => 'Choose how it was paid.';

  @override
  String get paymentReferenceOptional => 'Reference (optional)';

  @override
  String get paymentReferenceHelp =>
      'For example the mobile money transaction ID or the bank reference.';

  @override
  String get noteOptional => 'Note (optional)';

  @override
  String get leaseEndedShort => 'ended';

  @override
  String get addCharge => 'Add charge';

  @override
  String get chargeKind => 'What it is for';

  @override
  String get openingBalanceHelp =>
      'What the tenant already owed before you started using the app. It is not counted as this year\'s income.';

  @override
  String get chargeAmount => 'Amount';

  @override
  String get chargeDueDate => 'Due on';

  @override
  String get chargeNote => 'What it is';

  @override
  String get chargeNoteNeeded => 'Say what this charge is for.';

  @override
  String get paymentTitle => 'Payment';

  @override
  String get paymentGone => 'This payment is no longer here';

  @override
  String get receiptAfterSync => 'Receipt after sync';

  @override
  String get receiptTitle => 'Receipt';

  @override
  String get receiptNumber => 'Number';

  @override
  String get numberAfterSync => 'Number after sync';

  @override
  String get receivedFrom => 'Received from';

  @override
  String get paymentReference => 'Reference';

  @override
  String get note => 'Note';

  @override
  String get openReceipt => 'Open the receipt';

  @override
  String get shareReceipt => 'Share';

  @override
  String get creditAfterPayment => 'Credit after this payment';

  @override
  String get owedAfterPayment => 'Still owed after this payment';

  @override
  String get billingNotStarted =>
      'Rent is charged once this lease reaches the server.';

  @override
  String billingStartsOn(String date) {
    return 'Rent is charged from $date, ahead of each due day.';
  }

  @override
  String get chargesTitle => 'Charges';

  @override
  String get paymentsTitle => 'Payments';

  @override
  String get showAll => 'Show all';

  @override
  String lateSince(String date) {
    return 'Late since $date';
  }

  @override
  String get tenantCredit => 'Paid in advance';

  @override
  String get stillOwed => 'Still owed';

  @override
  String dueOn(String date) {
    return 'Due $date';
  }

  @override
  String paidOnDay(String date) {
    return 'Paid $date';
  }

  @override
  String get lateFee => 'Late fee';

  @override
  String get lateFeeHelp =>
      'Only if your lease sets one. It is added once to each charge still unpaid after the grace days.';

  @override
  String get lateFeeNone => 'None';

  @override
  String get lateFeeFixed => 'A fixed amount';

  @override
  String get lateFeePercent => 'A percentage of what is unpaid';

  @override
  String get lateFeeAmount => 'Late fee amount';

  @override
  String get lateFeePercentOfUnpaid => 'Percentage of what is unpaid';

  @override
  String get lateFeePercentInvalid => 'Enter a percentage above 0, up to 100.';

  @override
  String get lateFeeGraceDays => 'Grace days';

  @override
  String get lateFeeGraceHelp =>
      'Days after the due day before the fee is added.';

  @override
  String percentOfUnpaid(String percent) {
    return '$percent% of what is unpaid';
  }

  @override
  String lateFeeValue(String fee, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$fee after $_temp0';
  }

  @override
  String get billingTitle => 'Rent and payments';

  @override
  String get moneySummary => 'In all';

  @override
  String get arrearsTitle => 'Who is late';

  @override
  String arrearsDetail(String amount, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$amount late for $_temp0';
  }

  @override
  String get recentPayments => 'Recent payments';

  @override
  String get noPaymentsYet => 'No payments yet';

  @override
  String get noPaymentsYetText =>
      'Payments you record, in cash, by bank or by mobile money, appear here with their receipts.';

  @override
  String get lateInAll => 'Late';

  @override
  String get owedInAll => 'Still owed';

  @override
  String get billingShow => 'Show';

  @override
  String billingUnpaid(int count) {
    return 'Unpaid ($count)';
  }

  @override
  String billingPaid(int count) {
    return 'Paid ($count)';
  }

  @override
  String get billingNothingUnpaid => 'Nothing left to pay.';

  @override
  String get tenantNothingBilled =>
      'Your landlord has not charged anything yet.';

  @override
  String leaseFrom(String date) {
    return 'From $date';
  }

  @override
  String nextCharge(String date) {
    return 'Next charge, due $date';
  }

  @override
  String get seePayments => 'See payments';

  @override
  String get seeLease => 'See the lease';

  @override
  String get importTenants => 'Import tenants';

  @override
  String importIntro(int max) {
    return 'Bring in the tenants you already have, with their units, leases, deposits and what they still owe. Nothing is saved until you check the rows and import them. Up to $max rows at a time.';
  }

  @override
  String get importFromFile => 'A spreadsheet (CSV or Excel)';

  @override
  String get importFromFileText =>
      'Save an older .xls file as .xlsx or CSV first.';

  @override
  String get importFromCamera => 'Take photos of a register';

  @override
  String get importFromGallery => 'Choose photos of a register';

  @override
  String get importPhotosText =>
      'Printed registers read best. Handwriting often reads poorly: you then type what the phone could not read.';

  @override
  String get importReading => 'Reading the document…';

  @override
  String get importNeedsConnection => 'Importing needs a connection.';

  @override
  String get importFileNotSupported =>
      'This file cannot be read. Save it as .xlsx or CSV and try again.';

  @override
  String get importFileTooLarge => 'This file is too large: up to 5 MB.';

  @override
  String get importNothingFound => 'No rows were found in this document.';

  @override
  String importTooManyRows(int count, int max) {
    return 'This document has $count rows. Import up to $max at a time: split it, for example one file per building.';
  }

  @override
  String get importColumnsTitle => 'Match the columns';

  @override
  String get importColumnsHelp =>
      'Say what each column holds. Columns you leave out are not imported.';

  @override
  String get importFirstRowHeadings => 'The first row holds the headings';

  @override
  String importColumn(int number) {
    return 'Column $number';
  }

  @override
  String importColumnSample(String values) {
    return 'For example: $values';
  }

  @override
  String get importColumnHolds => 'Holds';

  @override
  String get importColumnLeaveOut => 'Leave out';

  @override
  String get importColumnsNeeded =>
      'Choose the columns with the tenant\'s name and the unit.';

  @override
  String get importFieldBuildingAddress => 'Building address';

  @override
  String get importFieldBalanceOwed => 'Owed before (opening balance)';

  @override
  String get importFieldBalanceDueDate => 'Owed since';

  @override
  String get importFieldDepositPaid => 'Deposit paid';

  @override
  String get importFieldRentPeriod => 'Rent period';

  @override
  String get importFieldNotes => 'Notes';

  @override
  String get importReviewTitle => 'Review the import';

  @override
  String get importReviewHelp =>
      'Nothing is saved until you import. Open a row to correct it or leave it out.';

  @override
  String get importDefaultsTitle => 'For rows that do not say';

  @override
  String get importDefaultBuilding => 'Building';

  @override
  String get importBuildingFromDocument => 'As in the document';

  @override
  String get importNoDefault => 'Not set';

  @override
  String get importCheck => 'Check the rows';

  @override
  String importChecking(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rows',
      one: '1 row',
    );
    return 'Checking $_temp0…';
  }

  @override
  String importSave(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rows',
      one: '1 row',
    );
    return 'Import $_temp0';
  }

  @override
  String get importSaving => 'Importing…';

  @override
  String importAllReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'All $count rows are ready.',
      one: 'The row is ready.',
    );
    return '$_temp0';
  }

  @override
  String get importNoRowIncluded => 'Every row is left out.';

  @override
  String get importNoLongerValid =>
      'Some rows are no longer valid. Check the rows again.';

  @override
  String get importConfirmUnsure =>
      'Open the rows marked \"to check\", confirm their values, then check the rows again.';

  @override
  String get importRowReady => 'Ready';

  @override
  String importRowToFix(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count to fix',
      one: '1 to fix',
    );
    return '$_temp0';
  }

  @override
  String importRowToCheck(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count to check',
      one: '1 to check',
    );
    return '$_temp0';
  }

  @override
  String get importRowNotChecked => 'Not checked yet';

  @override
  String get importRowLeftOut => 'Left out';

  @override
  String importRowTitle(int number) {
    return 'Row $number';
  }

  @override
  String get importUnsureNote =>
      'The phone was unsure of this value: check it.';

  @override
  String get importUnreadableNote => 'This value cannot be read. Correct it.';

  @override
  String get importCreditNote =>
      'Paid ahead: leave this empty and record a payment after the import.';

  @override
  String get importLeaveOut => 'Leave this row out';

  @override
  String importSameTenantAs(int row) {
    return 'Same tenant as row $row';
  }

  @override
  String importTenantExists(String name) {
    return '$name already has this phone number or email.';
  }

  @override
  String importLinkTenant(String name) {
    return 'Link to $name';
  }

  @override
  String importLinkedTo(String name) {
    return 'Linked to $name';
  }

  @override
  String get importUnlinkTenant => 'Remove the link';

  @override
  String get importSeePhoto => 'See the photo';

  @override
  String get importDoneTitle => 'Import complete';

  @override
  String importDoneText(int tenants, int leases, int units, int buildings) {
    String _temp0 = intl.Intl.pluralLogic(
      tenants,
      locale: localeName,
      other: '$tenants tenants',
      one: '1 tenant',
    );
    String _temp1 = intl.Intl.pluralLogic(
      leases,
      locale: localeName,
      other: '$leases leases',
      one: '1 lease',
    );
    String _temp2 = intl.Intl.pluralLogic(
      units,
      locale: localeName,
      other: '$units new units',
      one: '1 new unit',
    );
    String _temp3 = intl.Intl.pluralLogic(
      buildings,
      locale: localeName,
      other: '$buildings new buildings',
      one: '1 new building',
    );
    return 'Imported $_temp0 and $_temp1, with $_temp2 and $_temp3. They appear on this phone after the next sync.';
  }

  @override
  String get navInbox => 'Inbox';

  @override
  String get inboxTitle => 'Notifications';

  @override
  String get inboxEmpty => 'No notifications yet';

  @override
  String get inboxEmptyText => 'Reminders, payments and messages appear here.';

  @override
  String get inboxMarkAllRead => 'Mark all as read';

  @override
  String get inboxUnread => 'Unread';

  @override
  String get pushCardTitle => 'Get rent reminders and receipts';

  @override
  String get pushCardText =>
      'Allow notifications so you hear about payments, rent due and messages, even when the app is closed.';

  @override
  String get pushAllow => 'Allow';

  @override
  String get pushNotNow => 'Not now';

  @override
  String get pushOffTitle => 'Notifications are off';

  @override
  String get pushOffText =>
      'You will miss rent reminders and payment confirmations.';

  @override
  String get pushTurnOn => 'Turn on';

  @override
  String get pushStatusOn => 'On: reminders and payments reach this phone.';

  @override
  String get pushStatusOff =>
      'Off: you see notifications only when you open the app.';

  @override
  String get pushStatusUnavailable =>
      'This phone cannot receive notifications: you see them when you open the app.';

  @override
  String get channelMoney => 'Payments and charges';

  @override
  String get channelMoneyText =>
      'Payments recorded, charges, deposits and reversals.';

  @override
  String get channelReminders => 'Reminders';

  @override
  String get channelRemindersText => 'Rent due, late rent and lease dates.';

  @override
  String get channelActions => 'Actions needed';

  @override
  String get channelActionsText => 'Requests to join and leases to confirm.';

  @override
  String get channelAccount => 'Account';

  @override
  String get channelAccountText =>
      'Your access, your role and changes not saved.';

  @override
  String get channelAnnouncements => 'Announcements';

  @override
  String get channelAnnouncementsText =>
      'Messages from your landlord to your building.';

  @override
  String notifWho(String tenant, String place) {
    return '$tenant ($place)';
  }

  @override
  String get notifChargeIssued => 'New charge';

  @override
  String notifChargeIssuedText(
    String charge,
    String amount,
    String place,
    String date,
  ) {
    return '$charge of $amount for $place, due on $date.';
  }

  @override
  String get notifPaymentRecorded => 'Payment recorded';

  @override
  String notifPaymentRecordedText(String amount, String date, String place) {
    return '$amount paid on $date for $place.';
  }

  @override
  String get notifReversed => 'A record was reversed';

  @override
  String notifReversedText(
    String record,
    String amount,
    String place,
    String reason,
  ) {
    return '$record of $amount for $place was reversed: $reason';
  }

  @override
  String get notifDeposit => 'Deposit update';

  @override
  String notifDepositText(String entry, String amount, String place) {
    return '$entry: $amount for $place.';
  }

  @override
  String get notifLeaseToConfirm => 'Please confirm your lease';

  @override
  String notifLeaseToConfirmText(String place) {
    return 'Check the terms of your lease for $place and confirm them.';
  }

  @override
  String get notifLeaseConfirmed => 'Lease confirmed';

  @override
  String notifLeaseConfirmedText(String tenant, String place) {
    return '$tenant confirmed the lease for $place.';
  }

  @override
  String get notifLeaseEnded => 'Lease ended';

  @override
  String notifLeaseEndedText(String place, String date) {
    return 'Your lease for $place ended on $date.';
  }

  @override
  String get notifJoinRequest => 'New request to join';

  @override
  String notifJoinRequestText(String name) {
    return '$name asks to join as a tenant.';
  }

  @override
  String notifJoinRequestMessage(String name, String message) {
    return '$name asks to join as a tenant: $message';
  }

  @override
  String get notifJoinAccepted => 'Request accepted';

  @override
  String notifJoinAcceptedText(String organisation) {
    return '$organisation accepted your request.';
  }

  @override
  String get notifJoinDeclined => 'Request declined';

  @override
  String notifJoinDeclinedText(String organisation) {
    return '$organisation declined your request.';
  }

  @override
  String get notifLandlordApproved => 'You are approved as a landlord';

  @override
  String get notifLandlordApprovedText =>
      'You can now add your properties and tenants.';

  @override
  String get notifLandlordRefused => 'Landlord request not approved';

  @override
  String notifLandlordRefusedText(String reason) {
    return 'Reason: $reason';
  }

  @override
  String notifMemberAdded(String organisation) {
    return 'Added to $organisation';
  }

  @override
  String get notifRoleChanged => 'Your role changed';

  @override
  String notifRoleText(String organisation, String role) {
    return 'Your role at $organisation: $role.';
  }

  @override
  String get notifRentDue => 'Rent due today';

  @override
  String notifRentDueText(String amount, String place) {
    return '$amount is due today for $place.';
  }

  @override
  String get notifRentLate => 'Rent is late';

  @override
  String notifRentLateText(String amount, String place, String date) {
    return '$amount for $place is unpaid since $date.';
  }

  @override
  String get notifTenantLate => 'A tenant is late';

  @override
  String get notifTenantReminded => 'Tenant reminded again';

  @override
  String notifTenantRemindedText(String amount, String place, String date) {
    return 'Reminded again: $amount for $place unpaid since $date.';
  }

  @override
  String get notifLeaseEnding => 'Lease ending soon';

  @override
  String notifLeaseEndingText(String place, String date) {
    return 'The lease of $place ends on $date.';
  }

  @override
  String get notifNoticeDeadline => 'Notice deadline soon';

  @override
  String notifNoticeDeadlineText(String place, String date) {
    return 'Last day to give notice for $place: $date.';
  }

  @override
  String notifAnnouncementFrom(String sender) {
    return 'From $sender';
  }

  @override
  String get notifChangeRefused => 'Change not saved';

  @override
  String notifChangeRefusedText(String record) {
    return 'Your offline change to $record was not saved: someone changed it after you.';
  }

  @override
  String get notifSomeRecord => 'a record';

  @override
  String get notifYouEntered => 'What you entered';

  @override
  String get notifFieldName => 'Name';

  @override
  String get notifFieldEndedOn => 'Ended on';

  @override
  String get notifApplyAgain => 'Apply again';

  @override
  String get notifAppliedAgain => 'Sent again. It shows once synced.';

  @override
  String get notifRefusedGone =>
      'What you entered is no longer kept (50 days have passed).';

  @override
  String get notifUnknown => 'New notification';

  @override
  String get notifUnknownText => 'Update the app to see it.';

  @override
  String get notifOpen => 'Open';

  @override
  String get announceNew => 'New announcement';

  @override
  String get announceTo => 'Send to';

  @override
  String get announceAllBuildings => 'All buildings';

  @override
  String get announceTitleField => 'Title';

  @override
  String get announceBody => 'Message';

  @override
  String get announceSend => 'Send';

  @override
  String announceConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Send to $count tenants?',
      one: 'Send to 1 tenant?',
    );
    return '$_temp0';
  }

  @override
  String get announceConfirmText =>
      'Tenants with the app and a running lease there receive it. It cannot be changed once sent.';

  @override
  String get announceNobody =>
      'No tenant there has the app with a running lease yet.';

  @override
  String get announceSent => 'Announcement sent';

  @override
  String get announceSentList => 'Sent announcements';

  @override
  String announceSentTo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'To $count tenants',
      one: 'To 1 tenant',
    );
    return '$_temp0';
  }

  @override
  String get announceNoneSent => 'No announcements sent yet';

  @override
  String get announceNeedsConnection =>
      'Sending an announcement needs a connection.';

  @override
  String get navRepairs => 'Repairs';

  @override
  String get repairCategoryWater => 'Water and plumbing';

  @override
  String get repairCategoryElectricity => 'Electricity';

  @override
  String get repairCategoryAppliances => 'Appliances';

  @override
  String get repairCategoryOpenings => 'Doors, windows and locks';

  @override
  String get repairCategoryStructure => 'Walls, roof and floors';

  @override
  String get repairCategoryPests => 'Pests';

  @override
  String get repairCategoryCleaning => 'Cleaning and waste';

  @override
  String get repairCategorySecurity => 'Security';

  @override
  String get repairCategoryOther => 'Other';

  @override
  String get repairUrgencyEmergency => 'Emergency';

  @override
  String get repairUrgencyEmergencyHint =>
      'Danger, flooding, no water or power, or the place cannot be locked.';

  @override
  String get repairUrgencyUrgent => 'Urgent';

  @override
  String get repairUrgencyUrgentHint => 'To fix within a few days.';

  @override
  String get repairUrgencyNormal => 'Normal';

  @override
  String get repairUrgencyNormalHint => 'Can wait for a convenient time.';

  @override
  String get repairStatusReported => 'Reported';

  @override
  String get repairStatusAssigned => 'Assigned';

  @override
  String get repairStatusInProgress => 'In progress';

  @override
  String get repairStatusDone => 'Done';

  @override
  String get repairStatusConfirmed => 'Confirmed';

  @override
  String get repairStatusCancelled => 'Cancelled';

  @override
  String repairsOpen(int count) {
    return 'Open ($count)';
  }

  @override
  String repairsClosed(int count) {
    return 'Closed ($count)';
  }

  @override
  String get repairsEmptyTitle => 'No repairs';

  @override
  String get repairsEmptyText =>
      'Problems reported by tenants, staff or you appear here.';

  @override
  String get myRepairsEmptyText =>
      'Report a problem in your home and follow it here.';

  @override
  String get repairsNoneClosed => 'No closed repairs yet.';

  @override
  String get repairReport => 'Report a problem';

  @override
  String get repairCommonAreas => 'Common areas';

  @override
  String repairReportedBy(String name, String date) {
    return 'Reported by $name on $date';
  }

  @override
  String get repairFieldWhere => 'Where';

  @override
  String get repairFieldCategory => 'What it is about';

  @override
  String get repairFieldUrgency => 'How urgent';

  @override
  String get repairFieldDescription => 'What is wrong';

  @override
  String get repairFieldDescriptionHint =>
      'For example: the kitchen tap leaks all the time.';

  @override
  String get repairDescriptionNeeded => 'Say what is wrong.';

  @override
  String get repairFieldMayEnter =>
      'Someone may come in while the tenant is away';

  @override
  String get repairFieldMayEnterMine => 'Someone may come in while I am away';

  @override
  String get repairFieldVisitTimes => 'Best time to visit (optional)';

  @override
  String get repairFieldVisitTimesHint => 'For example: weekdays after 5 pm';

  @override
  String get repairEditTitle => 'Change the details';

  @override
  String get repairMayEnterNo => 'Only when the tenant is home';

  @override
  String get repairAssignedTo => 'Assigned to';

  @override
  String get repairNotAssigned => 'Not assigned yet';

  @override
  String get repairWorkerPhone => 'Phone';

  @override
  String get repairPhotosProblem => 'Photos of the problem';

  @override
  String get repairPhotosWork => 'Photos of the work done';

  @override
  String get repairHistory => 'History';

  @override
  String get repairActionAssign => 'Assign';

  @override
  String get repairActionStart => 'Start work';

  @override
  String get repairActionDone => 'Mark done';

  @override
  String get repairActionConfirm => 'It is fixed';

  @override
  String get repairActionNotFixed => 'Not fixed';

  @override
  String get repairActionCancel => 'Cancel the repair';

  @override
  String get repairActionNote => 'Add a note';

  @override
  String repairHistoryReported(String name) {
    return 'Reported by $name';
  }

  @override
  String repairHistoryChanged(String name) {
    return '$name changed the details';
  }

  @override
  String repairHistoryAssigned(String name, String assignee) {
    return '$name assigned it to $assignee';
  }

  @override
  String repairHistoryStarted(String name) {
    return '$name started the work';
  }

  @override
  String repairHistoryDone(String name) {
    return '$name marked it done';
  }

  @override
  String repairHistoryConfirmed(String name) {
    return '$name confirmed it is fixed';
  }

  @override
  String repairHistoryNotFixed(String name) {
    return '$name said it is not fixed';
  }

  @override
  String repairHistoryCancelled(String name) {
    return '$name cancelled it';
  }

  @override
  String repairHistoryNote(String name) {
    return '$name added a note';
  }

  @override
  String get repairYou => 'You';

  @override
  String repairRating(int rating) {
    return 'Rating: $rating out of 5';
  }

  @override
  String get repairWhy => 'Say why';

  @override
  String get repairWhyNeeded => 'Say why.';

  @override
  String get repairDoneNote => 'What was done (optional)';

  @override
  String get repairAssignTitle => 'Who fixes it?';

  @override
  String get repairAssignMember => 'Someone in your team';

  @override
  String get repairAssignWorker => 'Someone from outside';

  @override
  String get repairWorkerName => 'Name';

  @override
  String get repairWorkerNameNeeded => 'Give their name.';

  @override
  String get repairWorkerPhoneOptional => 'Phone (optional)';

  @override
  String get repairChooseMember => 'Choose a person.';

  @override
  String get repairConfirmTitle => 'Is it fixed?';

  @override
  String get repairRateLabel => 'How was the work? (optional)';

  @override
  String repairStars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stars',
      one: '1 star',
    );
    return '$_temp0';
  }

  @override
  String get repairCommentOptional => 'Comment (optional)';

  @override
  String get repairCancelTitle => 'Cancel this repair?';

  @override
  String get repairNotFixedTitle => 'What is still wrong?';

  @override
  String get repairDoneTitle => 'Mark the repair done?';

  @override
  String get repairCosts => 'Costs';

  @override
  String get repairCostsTotal => 'Total';

  @override
  String get repairCostRecord => 'Record a cost';

  @override
  String get repairCostTitle => 'Repair cost';

  @override
  String get repairCostPaidTo => 'Paid to (optional)';

  @override
  String get repairCostReverseTitle => 'Reverse this cost?';

  @override
  String get repairCostsNone => 'No costs recorded.';

  @override
  String tenantHomeRepairs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count repairs in progress',
      one: '1 repair in progress',
    );
    return '$_temp0';
  }

  @override
  String get repairTenantDoneHint => 'The work is marked done. Is it fixed?';

  @override
  String get channelRepairs => 'Repairs';

  @override
  String get channelRepairsText => 'Repair requests and how they progress.';

  @override
  String get notifRepairReported => 'New repair request';

  @override
  String get notifRepairEmergency => 'Emergency repair request';

  @override
  String notifRepairReportedText(String category, String place, String name) {
    return '$category at $place, reported by $name.';
  }

  @override
  String notifRepairLoggedText(String category, String place) {
    return 'Your landlord logged a repair for you: $category at $place.';
  }

  @override
  String get notifRepairChanged => 'Repair details changed';

  @override
  String notifRepairChangedText(String category, String place, String name) {
    return '$category at $place: $name changed the details.';
  }

  @override
  String get notifRepairAssigned => 'Repair assigned to you';

  @override
  String notifRepairPlaceText(String category, String place) {
    return '$category at $place.';
  }

  @override
  String get notifRepairMoved => 'Repair moved to someone else';

  @override
  String notifRepairMovedText(String category, String place, String assignee) {
    return '$category at $place is now with $assignee.';
  }

  @override
  String get notifRepairTenantAssigned => 'Your repair was assigned';

  @override
  String notifRepairTenantAssignedText(
    String assignee,
    String category,
    String place,
  ) {
    return '$assignee will fix $category at $place.';
  }

  @override
  String get notifRepairStarted => 'Repair work started';

  @override
  String get notifRepairDone => 'Repair marked done';

  @override
  String notifRepairDoneByText(String category, String place, String name) {
    return '$category at $place, by $name.';
  }

  @override
  String get notifRepairDoneTenant => 'Repair done: is it fixed?';

  @override
  String notifRepairDoneTenantText(String category, String place) {
    return '$category at $place. Confirm it, or say it is not fixed.';
  }

  @override
  String get notifRepairConfirmed => 'Repair confirmed';

  @override
  String notifRepairConfirmedText(String category, String place) {
    return '$category at $place: the tenant confirmed it is fixed.';
  }

  @override
  String get notifRepairNotFixed => 'Repair not fixed';

  @override
  String notifRepairNoteText(String category, String place, String note) {
    return '$category at $place: $note';
  }

  @override
  String get notifRepairCancelled => 'Repair cancelled';

  @override
  String get notifRepairNote => 'New note on a repair';

  @override
  String get notifRepairPhotos => 'New photos on a repair';

  @override
  String notifRepairPhotosText(String name, String category, String place) {
    return '$name added photos: $category at $place.';
  }

  @override
  String get notifRepairRefused => 'Your repair change was not saved';

  @override
  String notifRepairRefusedText(
    String category,
    String place,
    String status,
    String action,
  ) {
    return '$category at $place is now $status: \"$action\", made offline, was not saved.';
  }

  @override
  String get notifExpenseRecorded => 'Cost recorded';

  @override
  String notifExpenseRecordedText(
    String amount,
    String category,
    String place,
  ) {
    return '$amount paid for $category at $place.';
  }

  @override
  String get repairFieldBuilding => 'Building';

  @override
  String get repairSend => 'Send';

  @override
  String get repairDetails => 'Details';

  @override
  String get repairGone => 'This repair is no longer here.';

  @override
  String get repairAccess => 'Access';

  @override
  String get repairSeeAll => 'See repairs';

  @override
  String get channelTasks => 'Tasks';

  @override
  String get channelTasksText =>
      'Tasks given to you, and when they are done or due.';

  @override
  String get notifMemberInvited => 'You are invited';

  @override
  String notifMemberInvitedText(String organisation, String role) {
    return '$organisation invites you to join as $role. Answer in Settings.';
  }

  @override
  String get notifMemberJoined => 'New team member';

  @override
  String notifMemberJoinedText(String name, String role) {
    return '$name joined as $role.';
  }

  @override
  String get notifBuildingsChanged => 'Your buildings changed';

  @override
  String notifBuildingsChangedText(String organisation) {
    return '$organisation changed the buildings you work in.';
  }

  @override
  String get notifTaskAssigned => 'New task';

  @override
  String notifTaskAssignedText(String name, String title, String place) {
    return '$name gave you a task: $title ($place).';
  }

  @override
  String get notifTaskChanged => 'Task changed';

  @override
  String notifTaskChangedText(String name, String title, String place) {
    return '$name changed $title ($place).';
  }

  @override
  String get notifTaskDone => 'Task done';

  @override
  String notifTaskDoneText(String name, String title, String place) {
    return '$name finished $title ($place).';
  }

  @override
  String get notifTaskReopened => 'Task reopened';

  @override
  String notifTaskReopenedText(String name, String title, String place) {
    return '$name reopened $title ($place).';
  }

  @override
  String get notifTaskCancelled => 'Task cancelled';

  @override
  String notifTaskCancelledText(String name, String title, String place) {
    return '$name cancelled $title ($place).';
  }

  @override
  String get notifTaskDue => 'Task due today';

  @override
  String notifTaskDueText(String title, String place) {
    return '$title ($place) is due today.';
  }

  @override
  String get notifTaskOverdue => 'Task overdue';

  @override
  String notifTaskOverdueText(String title, String place, String date) {
    return '$title ($place) was due on $date.';
  }

  @override
  String get navMyWork => 'My work';

  @override
  String get tasksGive => 'Give a task';

  @override
  String tasksOpen(int count) {
    return 'Open ($count)';
  }

  @override
  String tasksClosed(int count) {
    return 'Closed ($count)';
  }

  @override
  String get tasksEmptyTitle => 'No tasks yet';

  @override
  String get tasksEmptyText =>
      'Give your team jobs to do, with a due date and photos of the work.';

  @override
  String get tasksNoneClosed => 'No closed tasks';

  @override
  String get taskEditTitle => 'Change the task';

  @override
  String get taskFieldTitle => 'What is to be done';

  @override
  String get taskFieldDetails => 'Details (optional)';

  @override
  String get taskFieldAssignee => 'Given to';

  @override
  String get taskFieldDue => 'Due date (optional)';

  @override
  String get taskFieldPhotoNeeded => 'A photo of the work is needed';

  @override
  String get taskFieldGivenBy => 'Given by';

  @override
  String get taskStatusOpen => 'Open';

  @override
  String get taskStatusDone => 'Done';

  @override
  String get taskStatusCancelled => 'Cancelled';

  @override
  String taskDueOn(String date) {
    return 'Due $date';
  }

  @override
  String get taskOverdue => 'Overdue';

  @override
  String get taskActionDone => 'Mark done';

  @override
  String get taskActionReopen => 'Reopen';

  @override
  String get taskActionCancel => 'Cancel the task';

  @override
  String get taskReopenTitle => 'Reopen the task?';

  @override
  String get taskCancelTitle => 'Cancel the task?';

  @override
  String get taskPhotoFirst => 'Add a photo of the work first.';

  @override
  String get taskPhotosTitle => 'Photos of the work';

  @override
  String get taskGone => 'This task is no longer here.';

  @override
  String taskHistoryCreated(String name, String assignee) {
    return '$name gave it to $assignee';
  }

  @override
  String taskHistoryChanged(String name) {
    return '$name changed the details';
  }

  @override
  String taskHistoryDone(String name) {
    return '$name marked it done';
  }

  @override
  String taskHistoryReopened(String name) {
    return '$name reopened it';
  }

  @override
  String taskHistoryCancelled(String name) {
    return '$name cancelled it';
  }

  @override
  String myWorkTasks(int count) {
    return 'Tasks ($count)';
  }

  @override
  String myWorkRepairs(int count) {
    return 'Repairs ($count)';
  }

  @override
  String get myWorkEmpty => 'Nothing to do for now.';

  @override
  String get teamTitle => 'Team';

  @override
  String get teamInvite => 'Invite';

  @override
  String get teamInvitations => 'Invitations';

  @override
  String teamInvitationPending(String date) {
    return 'Waiting until $date';
  }

  @override
  String get teamInvitationExpired => 'Expired';

  @override
  String get teamInvitationDeclined => 'Declined';

  @override
  String get teamCancelInvitation => 'Cancel the invitation';

  @override
  String teamBuildingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count buildings',
      one: '1 building',
      zero: 'No buildings',
    );
    return '$_temp0';
  }

  @override
  String get inviteMemberTitle => 'Invite someone';

  @override
  String get inviteContact => 'Phone number or email';

  @override
  String get inviteContactHint => 'They accept after signing in with it.';

  @override
  String get inviteRole => 'Role';

  @override
  String get inviteJobTitle => 'Job (optional)';

  @override
  String get inviteBuildings => 'Buildings they work in';

  @override
  String get inviteSend => 'Send the invitation';

  @override
  String inviteSent(String contact) {
    return 'Invitation sent. Ask them to open the app and sign in with $contact.';
  }

  @override
  String get jobCaretaker => 'Caretaker';

  @override
  String get jobSecurity => 'Security';

  @override
  String get jobCleaner => 'Cleaner';

  @override
  String get jobAccountant => 'Accountant';

  @override
  String get jobOther => 'Other';

  @override
  String get memberNoBuildings =>
      'No buildings yet: they see only their own tasks and repairs.';

  @override
  String get memberGone => 'This person is no longer in the team.';

  @override
  String get memberRemove => 'Remove from the team';

  @override
  String memberRemoveTitle(String name) {
    return 'Remove $name from the team?';
  }

  @override
  String myInvitationTitle(String organisation) {
    return 'Invitation from $organisation';
  }

  @override
  String myInvitationText(String name, String role) {
    return '$name invites you to join as $role.';
  }

  @override
  String get myInvitationAccept => 'Accept';

  @override
  String get myInvitationDecline => 'Decline';

  @override
  String get navExpenses => 'Expenses';

  @override
  String get allBuildings => 'All buildings';

  @override
  String get allCategories => 'All categories';

  @override
  String get periodLabel => 'Period';

  @override
  String get periodThisMonth => 'This month';

  @override
  String get periodLastMonth => 'Last month';

  @override
  String get periodLastThreeMonths => 'Last 3 months';

  @override
  String get periodThisYear => 'This year';

  @override
  String get periodChoose => 'Choose dates';

  @override
  String get periodTooLong => 'Choose a period of one year at most.';

  @override
  String get unitLet => 'Let';

  @override
  String get dashboardDueThisMonth => 'Due this month';

  @override
  String dashboardPaidOf(String amount) {
    return '$amount of it paid';
  }

  @override
  String dashboardReceived(String amount) {
    return 'Received this month: $amount';
  }

  @override
  String get dashboardOccupancy => 'Units let';

  @override
  String dashboardLetOf(int let, int total) {
    return '$let of $total';
  }

  @override
  String get dashboardNoBuildings => 'No buildings yet';

  @override
  String get dashboardNoBuildingsText =>
      'Add your buildings in Properties to see your rent and units here.';

  @override
  String get dashboardNothingNeedsAttention => 'Nothing needs your attention';

  @override
  String attentionRepairUnassigned(String urgency) {
    return '$urgency · nobody assigned yet';
  }

  @override
  String attentionTaskOverdue(int days, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days overdue',
      one: '1 day overdue',
    );
    return '$_temp0, due $date';
  }

  @override
  String get attentionJoinRequest => 'Asks to join as a tenant';

  @override
  String get moneyPaidOutThisMonth => 'Paid out this month';

  @override
  String get moneyPaidOutInAll => 'Expenses in all';

  @override
  String get seeExpenses => 'See expenses';

  @override
  String get recordExpense => 'Record expense';

  @override
  String get expenseCategory => 'Category';

  @override
  String get expenseCategoryNeeded => 'Choose a category.';

  @override
  String get expenseCategoryRepairs => 'Repairs';

  @override
  String get expenseCategoryStaff => 'Staff wages';

  @override
  String get expenseCategoryCleaning => 'Cleaning';

  @override
  String get expenseCategorySecurity => 'Security';

  @override
  String get expenseCategoryUtilities => 'Utilities';

  @override
  String get expenseCategoryInsurance => 'Insurance';

  @override
  String get expenseCategoryTaxesAndFees => 'Taxes and fees';

  @override
  String get expenseCategoryOther => 'Other';

  @override
  String get expenseBuilding => 'Building';

  @override
  String get expenseUnit => 'Unit';

  @override
  String get expenseWholeBuilding => 'Whole building';

  @override
  String get expenseDetails => 'Details';

  @override
  String get expensePaidTo => 'Paid to';

  @override
  String get expenseNote => 'Note';

  @override
  String get expenseSeeRepair => 'See the repair';

  @override
  String get expenseReceiptPhotos => 'Receipt photos';

  @override
  String get expenseNoReceipt => 'No photo of the receipt.';

  @override
  String get expenseGone => 'This expense is no longer here.';

  @override
  String get noExpensesYet => 'No expenses yet';

  @override
  String get noExpensesYetText =>
      'Record what you pay for your buildings: repairs, wages, cleaning and more.';

  @override
  String get noExpensesFound => 'No expenses for this choice';

  @override
  String get reportCharged => 'Charged';

  @override
  String get reportChargedTotal => 'Income charged';

  @override
  String get reportChargedNote =>
      'Charges count on the day they were issued, less credits and reversals. Deposits are held, not earned: only deductions kept count. Amounts owed before the app are left out.';

  @override
  String get reportDepositDeductions => 'Deposit deductions kept';

  @override
  String get reportMoneyInOut => 'Money in and out';

  @override
  String get reportReceived => 'Received from tenants';

  @override
  String get reportPaidOut => 'Paid out';

  @override
  String get reportNet => 'Received less paid out';

  @override
  String get reportNothing => 'Nothing charged in this period.';

  @override
  String get statementTitle => 'Statement';

  @override
  String get statementText =>
      'The same period and building as a PDF: each tenant\'s balance, the income, the money paid out and the net.';

  @override
  String get statementOpen => 'Open the statement';

  @override
  String get statementShare => 'Share';

  @override
  String get updateAppTitle => 'Update the app';

  @override
  String get updateAppMessage =>
      'This version of the app is too old to keep working. Update it from the store. What you changed without a connection stays on this phone and is sent after the update.';

  @override
  String get updateAppOpenStore => 'Open the store';

  @override
  String get updateAppCheckAgain => 'Check again';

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
