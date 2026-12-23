// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Blood Donor Finder';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get nepali => 'नेपाली';

  @override
  String get theme => 'Theme';

  @override
  String get light => 'Light';

  @override
  String get dark => 'Dark';

  @override
  String get system => 'System';

  @override
  String get loading => 'Loading…';

  @override
  String get back => 'Back';

  @override
  String get themeToggle => 'Toggle theme';

  @override
  String get splashTitle => 'Blood Donor Finder';

  @override
  String get splashTagline => 'Calm, fast donor matching across Nepal';

  @override
  String get splashPrivacyChip => 'Privacy-first • Verified community';

  @override
  String get splashEmergencyCaption =>
      'Emergency? Request takes under 1 minute';

  @override
  String get languageTitle => 'Choose your language';

  @override
  String get languageTitleSecondary => 'आफ्नो भाषा छान्नुहोस्';

  @override
  String get languageSubtitle =>
      'You can switch between English and Nepali anytime in Settings.';

  @override
  String get languageEnglishSubtitle => 'Clear, calm English interface';

  @override
  String get languageNepaliSubtitle => 'सहज र स्पष्ट नेपाली भाषा';

  @override
  String get continueInEnglish => 'Continue in English';

  @override
  String get continueInNepali => 'नेपालीमा अगाडि बढ्नुहोस्';

  @override
  String get continueLabel => 'Continue';

  @override
  String get onboardingTitle1 => 'Find compatible donors nearby';

  @override
  String get onboardingBody1 =>
      'Create an urgent blood request in under one minute and notify verified donors near your hospital.';

  @override
  String get onboardingTitle2 => 'Your privacy comes first';

  @override
  String get onboardingBody2 =>
      'Phone numbers and exact locations are never shown until a donor chooses to accept your request.';

  @override
  String get onboardingTitle3 => 'Safe, calm coordination';

  @override
  String get onboardingBody3 =>
      'Track donor responses live, follow simple safety tips, and keep a clear record of every donation.';

  @override
  String get skip => 'Skip';

  @override
  String get next => 'Next';

  @override
  String get getStarted => 'Get started';

  @override
  String get retry => 'Retry';

  @override
  String get emailLoginTitle => 'Sign in with your email';

  @override
  String get emailLoginSubtitle =>
      'Enter your email and we\'ll send you a 6-digit verification code.';

  @override
  String get emailLabel => 'Email address';

  @override
  String get emailHint => 'name@example.com';

  @override
  String get emailPrivacyNote =>
      'Your phone number and location stay private until you accept a request.';

  @override
  String get sendCode => 'Send code';

  @override
  String get otpTitle => 'Enter verification code';

  @override
  String otpSentTo(String email) {
    return 'Sent to $email';
  }

  @override
  String get otpInputLabel => '6-digit verification code';

  @override
  String resendInSeconds(int seconds) {
    return 'Resend code in ${seconds}s';
  }

  @override
  String get resendCodePrompt => 'Didn\'t receive the code?';

  @override
  String get resend => 'Resend';

  @override
  String get changeEmail => 'Change email';

  @override
  String get verifyAndContinue => 'Verify & Continue';

  @override
  String get completeProfileTitle => 'Complete Profile';

  @override
  String get fullNameLabel => 'Full name';

  @override
  String get phoneLabel => 'Phone number';

  @override
  String get phonePrefix => '+977';

  @override
  String get phoneHint => '98XXXXXXXX';

  @override
  String get phonePrivacyNote =>
      'Your phone number is shown only to the person you are matched with, after a donor accepts.';

  @override
  String get saveAndGoHome => 'Save & Go to Home';

  @override
  String get logout => 'Log out';

  @override
  String get homePlaceholderTitle => 'Home';

  @override
  String get homePlaceholderBody => 'Home will be built in F04.';

  @override
  String get errorRequestFull =>
      'This blood request already has enough donors.';

  @override
  String get errorNotAllowed => 'You are not allowed to perform this action.';

  @override
  String get errorRateLimited =>
      'Too many attempts. Please wait a moment and try again.';

  @override
  String get errorPhoneRequired =>
      'A verified phone number is required to continue.';

  @override
  String get errorMustBe18 =>
      'You must be at least 18 years old to register as a donor.';

  @override
  String get errorAccountSuspended =>
      'Your account has been suspended. Please contact support.';

  @override
  String get errorRequestClosed => 'This blood request has been closed.';

  @override
  String get errorInvalidStatus =>
      'This request cannot be closed with that status.';

  @override
  String get errorAlreadyResponded =>
      'You have already responded to this request.';

  @override
  String get errorInvalidEmail => 'Please enter a valid email address.';

  @override
  String get errorOtpInvalid =>
      'That code is incorrect. Please check and try again.';

  @override
  String get errorOtpExpired =>
      'That code has expired. Please request a new code.';

  @override
  String get errorTooManyRequests =>
      'Too many attempts. Please wait a moment and try again.';

  @override
  String get errorPhoneInvalid =>
      'Enter a valid 10-digit Nepali mobile number starting with 9.';

  @override
  String get errorPhoneTaken =>
      'This phone number is already linked to another account.';

  @override
  String get errorNameRequired => 'Please enter your full name.';

  @override
  String get errorNetwork =>
      'No internet connection. Please check your connection and try again.';

  @override
  String get errorUnknown => 'Something went wrong. Please try again.';

  @override
  String get errorConsentRequired =>
      'Please confirm that you are 18 or older and consent to receive request alerts.';

  @override
  String get errorInvalidLocation =>
      'We couldn\'t use that location. Please try again.';

  @override
  String get errorInvalidDate => 'Please choose a valid date.';

  @override
  String get errorDistrictRequired => 'Please choose your district.';

  @override
  String get errorNotAuthenticated =>
      'Your session has expired. Please sign in again.';

  @override
  String get errorLocationServicesDisabled =>
      'Location services are off. Turn them on and try again.';

  @override
  String get errorLocationPermissionDenied =>
      'Location permission is needed to continue.';

  @override
  String get errorLocationPermissionDeniedForever =>
      'Location permission is blocked. Allow it in app settings and try again.';

  @override
  String get errorLocationUnavailable =>
      'Couldn\'t get your location. Check your connection and try again.';

  @override
  String get errorBloodGroupRequired => 'Please choose your blood group.';

  @override
  String get errorDobRequired => 'Please choose your date of birth.';

  @override
  String get errorLocationRequired =>
      'Please allow your approximate location to continue.';

  @override
  String get cancel => 'Cancel';

  @override
  String get close => 'Close';

  @override
  String get homeTitle => 'Home';

  @override
  String get donorHomeCardTitle => 'Donor profile';

  @override
  String get donorHomeCardSubtitle =>
      'Register as a donor or manage your availability.';

  @override
  String get donorProfileTitle => 'Donor profile';

  @override
  String get donorProfileEmptyTitle => 'You haven\'t registered as a donor yet';

  @override
  String get donorProfileEmptyBody =>
      'Join our verified community and help people nearby find compatible blood when every minute counts.';

  @override
  String get becomeDonor => 'Become a donor';

  @override
  String get donorVerified => 'Verified donor';

  @override
  String donorAge(int age) {
    return 'Age $age';
  }

  @override
  String get donorAgeLabel => 'Age';

  @override
  String get donorBloodGroupLabel => 'Blood group';

  @override
  String get donorDistrictLabel => 'District';

  @override
  String get donorLastDonationLabel => 'Last donation';

  @override
  String get donorNeverDonated => 'Never donated';

  @override
  String get donorAvailabilityTitle => 'Available to donate';

  @override
  String get donorAvailabilityOnSubtitle =>
      'You may receive urgent blood request alerts for your blood group.';

  @override
  String get donorAvailabilityOffSubtitle =>
      'When off, you will not receive requests.';

  @override
  String get donorAvailabilityUpdating => 'Updating availability…';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get donorProfileUpdated => 'Profile updated';

  @override
  String get donorPrivacyNote =>
      'Only your blood group and approximate area are shared with people who need help. Your phone number and exact location stay private until you accept a request.';

  @override
  String get donorSectionDetails => 'Donor details';

  @override
  String get donorRegisterTitle => 'Become a donor';

  @override
  String donorStepProgress(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get donorStepBloodGroupTitle => 'What is your blood group?';

  @override
  String get donorStepBloodGroupSubtitle =>
      'Choose the blood group written on your donor card or blood test report.';

  @override
  String get donorBloodGroupUnknown => 'Not sure? How to find out';

  @override
  String get donorBloodGroupHelpTitle => 'How to find your blood group';

  @override
  String get donorBloodGroupHelpBody =>
      'Check your blood donor card, a recent blood test report, or ask at any health facility. You can also register after a blood test confirms your group.';

  @override
  String get donorStepDobTitle => 'When were you born?';

  @override
  String get donorStepDobSubtitle =>
      'Donors must be at least 18 years old. Your date of birth is never shown publicly.';

  @override
  String get donorDobPickerLabel => 'Date of birth';

  @override
  String get donorDobPick => 'Choose date of birth';

  @override
  String get donorStepLocationTitle => 'Why we need your approximate location';

  @override
  String get donorStepLocationBody =>
      'We match you with nearby blood requests using an approximate area of about 1 km. Your exact GPS location is never shown before you accept a request.';

  @override
  String get donorLocationPrivacyPoint1 =>
      'We round your coordinates to two decimal places.';

  @override
  String get donorLocationPrivacyPoint2 =>
      'Your phone number and exact location stay private.';

  @override
  String get donorLocationAllow => 'Allow approximate location';

  @override
  String get donorLocationFinding => 'Finding your approximate location…';

  @override
  String get donorLocationFoundTitle => 'Approximate location saved';

  @override
  String get donorLocationFoundBody =>
      'We\'ll use your district and approximate area to match nearby requests.';

  @override
  String get donorLocationUpdate => 'Update location';

  @override
  String get donorLocationServicesTitle => 'Turn on location services';

  @override
  String get donorLocationServicesBody =>
      'Location is turned off on this device. Turn it on to continue, or try again.';

  @override
  String get donorLocationDeniedTitle => 'Location permission needed';

  @override
  String get donorLocationDeniedBody =>
      'We only use your approximate location to find nearby blood requests. Please allow location access to continue.';

  @override
  String get donorLocationDeniedForeverTitle =>
      'Location permission is blocked';

  @override
  String get donorLocationDeniedForeverBody =>
      'Allow location access for Blood Donor Finder in your device settings, then try again.';

  @override
  String get donorLocationUnavailableTitle => 'Couldn\'t find your location';

  @override
  String get donorLocationUnavailableBody =>
      'Check that location is on and you have a connection, then try again.';

  @override
  String get donorTryAgain => 'Try again';

  @override
  String get donorOpenLocationSettings => 'Open location settings';

  @override
  String get donorOpenAppSettings => 'Open app settings';

  @override
  String get donorStepDistrictTitle => 'Which district do you live in?';

  @override
  String get donorStepDistrictSubtitle =>
      'Choose the district where you can donate. We use it to match you with nearby requests.';

  @override
  String get donorDistrictSelect => 'Choose district';

  @override
  String get donorDistrictSearchHint => 'Search district';

  @override
  String get donorDistrictNoResults => 'No districts found';

  @override
  String get donorDistrictSearchClear => 'Clear search';

  @override
  String get donorStepLastDonationTitle => 'When did you last donate blood?';

  @override
  String get donorStepLastDonationSubtitle =>
      'This is optional. It helps us show a more accurate availability window.';

  @override
  String get donorLastDonationPick => 'Choose last donation date';

  @override
  String get donorLastDonationNone => 'I have never donated blood';

  @override
  String get donorStepConsentTitle => 'Review and register';

  @override
  String get donorStepConsentSubtitle =>
      'Check your details and confirm before joining the donor list.';

  @override
  String get donorSummaryLocation => 'Approximate location';

  @override
  String get donorSummaryLocationSet => 'Set (within about 1 km)';

  @override
  String get donorSummaryLocationMissing => 'Not set';

  @override
  String get donorConsentText =>
      'I am 18 years or older and consent to receive urgent blood request alerts when I am available.';

  @override
  String get donorPrivacyPolicy => 'Privacy Policy';

  @override
  String get donorTerms => 'Terms of Use';

  @override
  String get donorLegalPlaceholderTitle => 'Coming soon';

  @override
  String get donorLegalPlaceholderBody =>
      'This document will be available in the app soon.';

  @override
  String get donorRegisterButton => 'Register as a donor';

  @override
  String get donorPrevious => 'Previous';

  @override
  String get donorLeaveTitle => 'Leave donor registration?';

  @override
  String get donorLeaveBody =>
      'Your progress won\'t be saved if you leave now.';

  @override
  String get donorStay => 'Keep going';

  @override
  String get donorLeave => 'Leave';

  @override
  String get editDonorTitle => 'Edit donor profile';

  @override
  String get editDonorSubtitle =>
      'Keep your details up to date so we can match you with the right requests.';

  @override
  String get editDonorBloodGroupChangeTitle => 'Change your blood group?';

  @override
  String get editDonorBloodGroupChangeBody =>
      'Your blood group is used to match compatible requests. Make sure the new group is confirmed by a blood test or donor card.';

  @override
  String get editDonorBloodGroupChangeConfirm => 'Change blood group';

  @override
  String get editDonorLocationTitle => 'Approximate location';

  @override
  String get editDonorLocationSet => 'Location set';

  @override
  String get editDonorLocationNotSet =>
      'No location saved yet. Update your location before saving.';

  @override
  String get editDonorUpdateLocation => 'Update my location';

  @override
  String get editDonorSave => 'Save changes';

  @override
  String get editDonorNoProfile => 'Donor profile not found.';

  @override
  String get navHome => 'Home';

  @override
  String get navRequests => 'Requests';

  @override
  String get navHistory => 'History';

  @override
  String get navProfile => 'Profile';

  @override
  String get homeGreetingGeneric => 'Namaste';

  @override
  String homeGreetingName(String name) {
    return 'Namaste, $name';
  }

  @override
  String get homeSubtitleFindDonors => 'Find donors near you';

  @override
  String homeDonorSubtitle(String district, String bloodGroup) {
    return '$district • $bloodGroup';
  }

  @override
  String get homeNotifications => 'Notifications';

  @override
  String get homeLanguageToggleTooltip => 'Change language';

  @override
  String get languageShortNepali => 'नेपाली';

  @override
  String get languageShortEnglish => 'EN';

  @override
  String get homeRequestBloodTitle => 'Request Blood';

  @override
  String get homeRequestBloodSubtitle => 'Takes under 1 minute';

  @override
  String get homeNearbyTitle => 'Nearby urgent requests';

  @override
  String get homeViewAll => 'View all';

  @override
  String get homeAvailabilityPausedTitle => 'Unavailable right now';

  @override
  String get homeAvailabilityToggleLabel => 'Toggle availability';

  @override
  String get homeCouldNotLoadProfile => 'Couldn\'t load your donor profile';

  @override
  String get homeCouldNotLoadEligibility => 'Couldn\'t check eligibility';

  @override
  String get homeCouldNotLoadYourRequests => 'Couldn\'t load your requests';

  @override
  String get homeEligibilityCanDonateNow => 'You\'re eligible to donate now';

  @override
  String homeEligibilityInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Eligible to donate in $days days',
      one: 'Eligible to donate in 1 day',
    );
    return '$_temp0';
  }

  @override
  String get homeBecomeDonorTitle => 'Become a donor';

  @override
  String get homeBecomeDonorBody =>
      'Register to help people nearby find compatible blood.';

  @override
  String get homeMyRequestsTitle => 'Your open requests';

  @override
  String homeMyRequestsUnits(int units) {
    String _temp0 = intl.Intl.pluralLogic(
      units,
      locale: localeName,
      other: '$units units',
      one: '1 unit',
    );
    return '$_temp0';
  }

  @override
  String get offlineTitle => 'You\'re offline';

  @override
  String get offlineBody => 'Check your connection and try again.';

  @override
  String get retryConnection => 'Retry connection';

  @override
  String neededByDateTime(String dateTime) {
    return 'Needed by $dateTime';
  }

  @override
  String get nearbyRadiusLabel => 'Search radius';

  @override
  String nearbyRadiusOption(int km) {
    return '$km km';
  }

  @override
  String get nearbyFilterAll => 'All';

  @override
  String get nearbyFilterUrgent => 'Urgent & critical';

  @override
  String get nearbyFilterCanDonate => 'Can donate to';

  @override
  String get nearbyLocationExplanationTitle => 'Find requests near you';

  @override
  String get nearbyLocationExplanationBody =>
      'Allow location access to see nearby blood requests. Your approximate location is only used to sort requests by distance and is never shown to others.';

  @override
  String get nearbyUseMyLocation => 'Use my location';

  @override
  String get nearbyViewDetails => 'View details';

  @override
  String get nearbyDetailsTitle => 'Request details';

  @override
  String get nearbyDetailHospital => 'Hospital';

  @override
  String get nearbyDetailBloodGroup => 'Blood group needed';

  @override
  String get nearbyDetailUrgency => 'Urgency';

  @override
  String get nearbyDetailNeededBy => 'Needed by';

  @override
  String get nearbyDetailDistance => 'Approx. distance';

  @override
  String nearbyDistanceValue(String distance) {
    return '$distance km';
  }

  @override
  String nearbyDistanceAway(String distance) {
    return 'Approx. $distance km away';
  }

  @override
  String get urgencyNormal => 'Normal';

  @override
  String get urgencyUrgent => 'Urgent';

  @override
  String get urgencyCritical => 'Critical';

  @override
  String get nearbyYouCanHelp => 'You can help';

  @override
  String get nearbyEmptyTitle => 'All nearby requests are covered';

  @override
  String get nearbyEmptyBody =>
      'No open requests near you right now. We\'ll let you know if someone needs your help.';

  @override
  String get nearbyFilterEmptyTitle => 'No requests match this filter';

  @override
  String get nearbyFilterEmptyBody =>
      'Try another filter to see nearby requests.';

  @override
  String get nearbyClearFilter => 'Show all';

  @override
  String get nearbyErrorTitle => 'Couldn\'t load nearby requests';

  @override
  String get nearbyErrorBody => 'Please check your connection and try again.';

  @override
  String get nearbyOfflineTitle => 'You\'re offline';

  @override
  String get nearbyOfflineBody =>
      'Live donor requests need an internet connection. Reconnect to see updates.';

  @override
  String get nearbyRetryConnection => 'Retry connection';

  @override
  String get nearbyRequestUnavailable => 'This request is no longer available.';

  @override
  String get profileTabTitle => 'Profile';

  @override
  String get profileFallbackName => 'Your account';

  @override
  String get profileAccountSection => 'Account';

  @override
  String get profileEmailLabel => 'Email';

  @override
  String get profilePhoneLabel => 'Phone';

  @override
  String get profileNotAdded => 'Not added';

  @override
  String get profileDonorCardTitle => 'My donor profile';

  @override
  String get profileDonorCardEmptyTitle => 'Become a donor';

  @override
  String get profileDonorCardSubtitle =>
      'Register as a donor or manage your availability.';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get requestsPlaceholderBody =>
      'Blood request details and responses are coming in a future update.';

  @override
  String get historyPlaceholderBody =>
      'Your donation and request history will appear here soon.';

  @override
  String get notificationsPlaceholderBody =>
      'Request alerts and updates will appear here soon.';

  @override
  String get newRequestPlaceholderBody =>
      'Creating a blood request is coming in a future update.';

  @override
  String get requestNewTitle => 'Request blood';

  @override
  String get requestNewSubtitle =>
      'Tell us what is needed. Nearby donors will be alerted.';

  @override
  String requestStepOf(int step) {
    return 'Step $step of 2';
  }

  @override
  String get requestBloodGroupLabel => 'Blood group needed';

  @override
  String get requestUnitsLabel => 'Units needed';

  @override
  String requestUnitsValue(int units) {
    String _temp0 = intl.Intl.pluralLogic(
      units,
      locale: localeName,
      other: '$units units',
      one: '1 unit',
    );
    return '$_temp0';
  }

  @override
  String get requestUnitsDecrease => 'Decrease units';

  @override
  String get requestUnitsIncrease => 'Increase units';

  @override
  String get requestHospitalLabel => 'Hospital';

  @override
  String get requestHospitalHint => 'Search or enter the hospital name';

  @override
  String get requestRecentHospitals => 'Recent hospitals';

  @override
  String get requestMapSelect => 'Choose hospital location';

  @override
  String get requestMapChange => 'Change location';

  @override
  String get requestMapSelected => 'Hospital location selected';

  @override
  String get requestNeededByLabel => 'Needed by';

  @override
  String get requestPresetWithin3Hours => 'Within 3 hours';

  @override
  String get requestPresetToday => 'Today, 6 PM';

  @override
  String get requestPresetTomorrow => 'Tomorrow, 9 AM';

  @override
  String get requestPresetCustom => 'Pick date & time';

  @override
  String get requestUrgencyLabel => 'Urgency';

  @override
  String get requestUrgencyNormalHint => 'Within a day or two';

  @override
  String get requestUrgencyUrgentHint => 'Needed within hours';

  @override
  String get requestUrgencyCriticalHint => 'Life-threatening, act now';

  @override
  String get requestNoteLabel => 'Note for donors (optional)';

  @override
  String get requestNoteHint =>
      'Ward, entrance, or other helpful details. Don\'t include phone numbers.';

  @override
  String get requestNotePrivacyWarning =>
      'Please remove phone numbers or personal details from the note.';

  @override
  String get requestReviewButton => 'Review request';

  @override
  String get requestLeaveTitle => 'Discard this request?';

  @override
  String get requestLeaveBody => 'Your details won\'t be saved.';

  @override
  String get requestKeepEditing => 'Keep editing';

  @override
  String get requestDiscard => 'Discard';

  @override
  String get requestDuplicateTitle => 'You already have an open request';

  @override
  String get requestDuplicateBody =>
      'You can still send this request. Donors may see both requests.';

  @override
  String get requestSendAnyway => 'Send anyway';

  @override
  String get requestCancel => 'Cancel';

  @override
  String get requestOffline =>
      'You\'re offline. Reconnect to send this request.';

  @override
  String get requestSubmitFailed =>
      'Couldn\'t send your request. Please try again.';

  @override
  String get requestReviewTitle => 'Review request';

  @override
  String get requestReviewSubtitle =>
      'Check the details before alerting donors.';

  @override
  String get requestReviewBloodGroup => 'Blood group';

  @override
  String get requestReviewUnits => 'Units';

  @override
  String get requestReviewHospital => 'Hospital';

  @override
  String get requestReviewLocation => 'Location';

  @override
  String get requestReviewNeededBy => 'Needed by';

  @override
  String get requestReviewUrgency => 'Urgency';

  @override
  String get requestReviewNote => 'Note';

  @override
  String get requestReviewNoNote => 'No note added';

  @override
  String get requestReviewEdit => 'Edit';

  @override
  String get requestReviewPhoneTitle => 'Your phone number';

  @override
  String get requestReviewPhonePrivacy => 'Shared only with donors who accept.';

  @override
  String get requestReviewChangePhone => 'Change';

  @override
  String get requestReviewNotice =>
      'We\'ll alert compatible donors near the hospital. This does not guarantee a donor.';

  @override
  String get requestSendRequest => 'Send request';

  @override
  String get requestSending => 'Sending request…';

  @override
  String get requestSuccessTitle => 'Request sent';

  @override
  String get requestSuccessBody =>
      'We\'re alerting compatible donors near the hospital. You can track responses from Home.';

  @override
  String get requestViewRequest => 'View request';

  @override
  String get requestBackHome => 'Back to home';

  @override
  String get requestPlaceholderTitle => 'Request details';

  @override
  String get requestPlaceholderBody =>
      'Responses and donor matches for this request are coming in a future update.';

  @override
  String get requestMapTitle => 'Hospital location';

  @override
  String get requestMapInstructions =>
      'Drag the map so the pin sits on the hospital entrance.';

  @override
  String get requestMapUseCurrent => 'Use my location';

  @override
  String get requestMapConfirm => 'Use this location';

  @override
  String get requestMapLocating => 'Finding your location…';

  @override
  String get requestMapPermissionTitle => 'Location permission needed';

  @override
  String get requestMapPermissionBody =>
      'Allow location access to center the map on you. You can also drag the map and place the pin manually.';

  @override
  String get requestMapServicesTitle => 'Turn on location services';

  @override
  String get requestMapServicesBody =>
      'Location is off. You can still choose the hospital by dragging the map.';

  @override
  String get requestMapUnavailable =>
      'Couldn\'t get your location. Drag the map to choose the hospital.';

  @override
  String get requestMapOpenSettings => 'Open settings';

  @override
  String get requestMapTryAgain => 'Try again';

  @override
  String get requestMapBack => 'Back';

  @override
  String get requestPhoneMissing =>
      'Add a phone number so donors can reach you.';

  @override
  String get requestAddPhone => 'Add phone number';

  @override
  String get completeProfileEditTitle => 'Edit phone number';

  @override
  String get completeProfileSavePhone => 'Save phone number';

  @override
  String get errorInvalidUnits => 'Choose between 1 and 10 units.';

  @override
  String get errorHospitalRequired => 'Enter the hospital name.';

  @override
  String get errorInvalidHospitalName =>
      'Hospital name must be 2–100 characters.';

  @override
  String get errorNeededByRequired => 'Choose when the blood is needed.';

  @override
  String get errorNeededByTooSoon =>
      'Choose a time at least 15 minutes from now.';

  @override
  String get errorNeededByTooFar => 'Choose a time within the next 7 days.';

  @override
  String get errorNoteTooLong => 'Keep the note under 200 characters.';

  @override
  String get errorHospitalLocationRequired =>
      'Choose the hospital location on the map.';

  @override
  String get searchingTitle => 'Searching donors';

  @override
  String get searchingLoading => 'Checking for donors near the hospital…';

  @override
  String get searchingRadarLabel => 'Searching for compatible donors';

  @override
  String get searchingHeroSearching => 'Searching for donors';

  @override
  String get searchingHeroResponding => 'Donors are responding';

  @override
  String get searchingHeroEnoughAccepted => 'Enough donors accepted';

  @override
  String get searchingHeroFulfilled => 'Request fulfilled';

  @override
  String get searchingHeroCancelled => 'Request cancelled';

  @override
  String get searchingHeroExpired => 'Request expired';

  @override
  String searchingHeroSubtitle(
    Object bloodGroup,
    Object hospital,
    Object radius,
  ) {
    return 'We\'re alerting compatible $bloodGroup donors within $radius km of $hospital.';
  }

  @override
  String get searchingHeroSubtitleEnough =>
      'You have enough accepted donors for this request.';

  @override
  String get searchingFulfilledBody =>
      'Enough donors accepted. View them to coordinate the donation.';

  @override
  String get searchingCancelledBody =>
      'Donors can no longer see or respond to this request.';

  @override
  String get searchingExpiredBody =>
      'This request is no longer active. Create a new one if blood is still needed.';

  @override
  String get searchingLoadFailedTitle => 'Couldn\'t load this request';

  @override
  String get searchingNotFoundTitle => 'Request not found';

  @override
  String get searchingNotFoundBody =>
      'This request may have been removed, or you don\'t have access to it.';

  @override
  String searchingOfflineBanner(Object time) {
    return 'Offline — showing last updated $time';
  }

  @override
  String get searchingRefreshFailed =>
      'Couldn\'t refresh. Showing the latest data.';

  @override
  String get searchingLiveCounts => 'Live responses';

  @override
  String get searchingStatNotified => 'Notified';

  @override
  String get searchingStatAccepted => 'Accepted';

  @override
  String get searchingStatDeclined => 'Declined';

  @override
  String searchingAcceptedProgress(Object accepted, Object units) {
    return '$accepted of $units units accepted';
  }

  @override
  String get searchingAreaTitle => 'Search area';

  @override
  String searchingRadiusValue(Object radius) {
    return 'Within $radius km';
  }

  @override
  String searchingRadiusHint(Object maxRadius) {
    return 'We\'ll widen the search up to $maxRadius km if needed.';
  }

  @override
  String searchingNextBatchIn(num minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Next batch in $minutes minutes',
      one: 'Next batch in 1 minute',
    );
    return '$_temp0';
  }

  @override
  String get searchingNextBatchSoon => 'Next batch starting soon';

  @override
  String searchingExpiresIn(Object duration) {
    return 'Expires in $duration';
  }

  @override
  String get searchingExpiresSoon => 'Expires soon';

  @override
  String searchingDurationHoursMinutes(num hours, num minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours hours',
      one: '1 hour',
    );
    String _temp1 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes',
      one: '1 minute',
    );
    return '$_temp0 $_temp1';
  }

  @override
  String searchingDurationMinutes(num minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String get searchingAcceptedTitle => 'Donors accepted';

  @override
  String get searchingAcceptedTitleEnough => 'Enough donors accepted';

  @override
  String get searchingAcceptedBody =>
      'They\'re ready to donate. Open the request to view accepted donors.';

  @override
  String get searchingViewDonors => 'View donors';

  @override
  String get searchingNoDonorsTitle => 'No donors found nearby yet';

  @override
  String get searchingNoDonorsBody =>
      'We\'ll keep checking as donors register and widen the area. You can also:';

  @override
  String get searchingTipShare => 'Share your request with people you trust.';

  @override
  String get searchingTipReachable =>
      'Keep your phone nearby so you can respond quickly.';

  @override
  String get searchingTipExpand =>
      'Check back soon — the search area widens automatically.';

  @override
  String get searchingShare => 'Share request';

  @override
  String get searchingShareSubject => 'Blood request';

  @override
  String get searchingShareFailed =>
      'Couldn\'t open sharing. Please try again.';

  @override
  String get searchingCancelRequest => 'Cancel request';

  @override
  String get searchingCancelTitle => 'Cancel this request?';

  @override
  String get searchingCancelBody =>
      'Donors will stop receiving updates and won\'t be able to respond.';

  @override
  String get searchingKeepRequest => 'Keep request';

  @override
  String get searchingCancelling => 'Cancelling…';

  @override
  String get searchingCreateSimilar => 'Create similar request';

  @override
  String get searchingDetailsTitle => 'Request details';

  @override
  String get errorRequestNotFound => 'This request could not be found.';

  @override
  String get myRequestsTitle => 'My requests';

  @override
  String get myRequestsFilterAll => 'All';

  @override
  String get myRequestsFilterOpen => 'Open';

  @override
  String get myRequestsFilterCompleted => 'Completed';

  @override
  String get myRequestsFilterClosed => 'Closed';

  @override
  String get myRequestsStatusOpen => 'Open';

  @override
  String get myRequestsStatusCompleted => 'Completed';

  @override
  String get myRequestsStatusCancelled => 'Cancelled';

  @override
  String get myRequestsStatusExpired => 'Expired';

  @override
  String myRequestsAcceptedOfNeeded(int accepted, int needed) {
    return '$accepted accepted of $needed needed';
  }

  @override
  String myRequestsCreatedOn(String date) {
    return 'Created $date';
  }

  @override
  String get myRequestsEmptyTitle => 'No blood requests yet';

  @override
  String get myRequestsEmptyBody =>
      'Requests you send will appear here so you can track donor responses.';

  @override
  String get myRequestsEmptyFilteredTitle => 'No requests in this filter';

  @override
  String get myRequestsEmptyFilteredBody =>
      'Try switching filters or create a new blood request.';

  @override
  String get myRequestsLoadFailedTitle => 'Couldn\'t load your requests';

  @override
  String get myRequestsOfflineBanner =>
      'You\'re offline. Showing loaded requests.';

  @override
  String get myRequestsLoadMoreFailed => 'Couldn\'t load more requests.';

  @override
  String get myRequestsRefreshFailed => 'Couldn\'t refresh requests.';

  @override
  String get requestDetailTitle => 'Request details';

  @override
  String get requestDetailNoteLabel => 'Note';

  @override
  String get requestDetailMapTitle => 'Hospital location';

  @override
  String get requestDetailGetDirections => 'Get directions';

  @override
  String get requestDetailDirectionsFailed =>
      'Couldn\'t open maps on this device.';

  @override
  String get requestDetailTimelineTitle => 'Status timeline';

  @override
  String get requestDetailTimelineCreated => 'Request created';

  @override
  String requestDetailTimelineNotified(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count donors notified',
      one: '1 donor notified',
      zero: 'Waiting to notify nearby donors',
    );
    return '$_temp0';
  }

  @override
  String requestDetailTimelineAccepted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'First donor accepted ($count)',
      one: 'First donor accepted (1)',
      zero: 'Waiting for a donor to accept',
    );
    return '$_temp0';
  }

  @override
  String requestDetailTimelineDonated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count donations confirmed',
      one: '1 donation confirmed',
      zero: 'Donation at hospital',
    );
    return '$_temp0';
  }

  @override
  String get requestDetailTimelineCompleted => 'Completed';

  @override
  String get requestDetailTimelineCancelled => 'Cancelled';

  @override
  String get requestDetailTimelineExpired => 'Expired';

  @override
  String get requestDetailLiveTitle => 'Live search';

  @override
  String get requestDetailOpenLiveSearch => 'Open live search';

  @override
  String get requestDetailDonorsTitle => 'Donors';

  @override
  String requestDetailDonorNumber(int number) {
    return 'Donor $number';
  }

  @override
  String get requestDetailDonorStatusAccepted => 'Accepted';

  @override
  String get requestDetailDonorStatusDonated => 'Donated';

  @override
  String get requestDetailDonorEmptyTitle => 'No donors have accepted yet';

  @override
  String get requestDetailDonorEmptyBody =>
      'When a compatible donor accepts, they\'ll appear here anonymously.';

  @override
  String get requestDetailContactButton => 'Contact';

  @override
  String get requestDetailContactSoon => 'Available in the next update';

  @override
  String get requestDetailAgoJustNow => 'Accepted just now';

  @override
  String requestDetailAgoMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Accepted $minutes mins ago',
      one: 'Accepted 1 min ago',
    );
    return '$_temp0';
  }

  @override
  String requestDetailAgoHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Accepted $hours hrs ago',
      one: 'Accepted 1 hr ago',
    );
    return '$_temp0';
  }

  @override
  String requestDetailAgoDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Accepted $days days ago',
      one: 'Accepted 1 day ago',
    );
    return '$_temp0';
  }

  @override
  String get requestDetailMarkCompleted => 'Mark as completed';

  @override
  String get requestDetailCompleteTitle => 'Mark request as completed?';

  @override
  String get requestDetailCompleteBody =>
      'Confirm that you received the blood you needed. Notified donors will be informed that this request is now closed.';

  @override
  String get requestDetailConfirmComplete => 'Yes, completed';

  @override
  String get requestDetailCancelBody =>
      'Notified and accepted donors will be informed that blood is no longer needed.';

  @override
  String get requestDetailCompleting => 'Completing…';

  @override
  String get requestDetailBackButton => 'Go back';

  @override
  String get requestDetailOfflineBanner =>
      'You\'re offline. Showing last loaded details.';

  @override
  String get requestDetailRefreshFailed => 'Couldn\'t refresh details.';

  @override
  String get errorMatchNotFound => 'This request is no longer available.';

  @override
  String get requestsTabMyRequests => 'My requests';

  @override
  String get requestsTabForMe => 'For me';

  @override
  String get incomingFilterPending => 'Pending';

  @override
  String get incomingFilterAccepted => 'Accepted';

  @override
  String get incomingFilterPast => 'Past';

  @override
  String get incomingFilterAll => 'All';

  @override
  String get incomingListTitle => 'Requests for me';

  @override
  String incomingPendingBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pending requests',
      one: '1 pending request',
    );
    return '$_temp0';
  }

  @override
  String get incomingListEmptyTitle => 'No requests yet';

  @override
  String get incomingListEmptyBody =>
      'When someone nearby needs a compatible blood group, their request will appear here.';

  @override
  String get incomingListFilteredEmptyTitle => 'No requests in this filter';

  @override
  String get incomingListFilteredEmptyBody =>
      'Try another filter to see more requests.';

  @override
  String get incomingListLoadFailed => 'Couldn\'t load incoming requests.';

  @override
  String get incomingListOffline =>
      'You\'re offline. Check your connection and try again.';

  @override
  String get incomingListRefreshFailed =>
      'Couldn\'t refresh incoming requests.';

  @override
  String get incomingListLoadMoreFailed => 'Couldn\'t load more requests.';

  @override
  String incomingDistanceApprox(String distance) {
    return 'About $distance km away';
  }

  @override
  String incomingTimeLeftMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes left',
      one: '1 minute left',
      zero: 'Less than a minute left',
    );
    return '$_temp0';
  }

  @override
  String incomingTimeLeftHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours hours left',
      one: '1 hour left',
    );
    return '$_temp0';
  }

  @override
  String incomingTimeLeftDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left',
      one: '1 day left',
    );
    return '$_temp0';
  }

  @override
  String incomingUnits(int units) {
    String _temp0 = intl.Intl.pluralLogic(
      units,
      locale: localeName,
      other: '$units units needed',
      one: '1 unit needed',
    );
    return '$_temp0';
  }

  @override
  String get incomingStatusPending => 'Pending';

  @override
  String get incomingStatusAccepted => 'Accepted';

  @override
  String get incomingStatusDeclined => 'Declined';

  @override
  String get incomingStatusDonated => 'Donated';

  @override
  String get incomingExpired => 'Expired';

  @override
  String get incomingDetailTitle => 'Someone nearby needs blood';

  @override
  String get incomingDetailNotFoundTitle => 'Request not found';

  @override
  String get incomingDetailNotFoundBody =>
      'This request is no longer available to you.';

  @override
  String get incomingDetailLoadFailed => 'Couldn\'t load this request.';

  @override
  String get incomingDetailOffline =>
      'You\'re offline. Reconnect to load this request.';

  @override
  String get incomingClosedBanner => 'This request is closed.';

  @override
  String get incomingAcceptButton => 'Accept';

  @override
  String get incomingDeclineButton => 'Decline';

  @override
  String get incomingAcceptConfirmTitle => 'Accept this request?';

  @override
  String get incomingAcceptConfirmBody =>
      'If you accept, your name and phone number will be shown to the person who asked for blood.';

  @override
  String get incomingDeclineConfirmTitle => 'Decline this request?';

  @override
  String get incomingDeclineConfirmBody =>
      'You can no longer respond to this request after declining.';

  @override
  String get incomingNotNow => 'Not now';

  @override
  String get incomingAcceptSuccess =>
      'You accepted the request. Contact details are now available.';

  @override
  String get incomingDeclineSuccess => 'You declined the request.';

  @override
  String get incomingRequestFull =>
      'Enough donors have already accepted. Thank you!';

  @override
  String get incomingRequestClosed => 'This request is closed.';

  @override
  String get incomingContactCardTitle => 'Requester contact';

  @override
  String get incomingContactUnavailable => 'Contact is no longer available.';

  @override
  String get incomingContactLoading => 'Loading contact details…';

  @override
  String get incomingSafetyText =>
      'Blood donation is voluntary. Never pay or ask for money. Meet at the hospital and confirm with the hospital staff.';

  @override
  String get incomingReport => 'Report';

  @override
  String get incomingReportComingSoon =>
      'Reporting will be available in a future update.';

  @override
  String get incomingWithdrawButton => 'I can\'t donate anymore';

  @override
  String get incomingWithdrawTitle => 'Withdraw your acceptance?';

  @override
  String get incomingWithdrawBody =>
      'The requester will be notified that you can no longer donate.';

  @override
  String get incomingWithdrawSuccess => 'Your acceptance was withdrawn.';

  @override
  String get contactCall => 'Call';

  @override
  String get contactSms => 'SMS';

  @override
  String get contactCopyNumber => 'Copy number';

  @override
  String get contactNumberCopied => 'Number copied.';

  @override
  String get contactActionUnavailable =>
      'This action isn\'t available on your device. You can still copy the number.';

  @override
  String get contactDirections => 'Directions to hospital';

  @override
  String get contactDirectionsFailed => 'Couldn\'t open directions.';

  @override
  String get requesterContactSheetTitle => 'Donor contact';

  @override
  String get requesterContactSafetyText =>
      'Please confirm with the donor and the hospital.';

  @override
  String get requesterContactUnavailable => 'Contact is no longer available.';

  @override
  String get requesterContactLoading => 'Loading contact details…';

  @override
  String get donorLastDonationHelper =>
      'This updates automatically when a requester confirms your donation. You can also set it for donations outside the app.';

  @override
  String get requestDetailMarkDonated => 'Mark as donated';

  @override
  String get requestDetailMarkingDonated => 'Marking as donated…';

  @override
  String get markDonationDialogTitle => 'Mark this donation as completed?';

  @override
  String markDonationDialogBody(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'Confirm that this donor has donated blood. This cannot be undone. The donor\'s last donation date will update, and they won\'t be eligible to donate again for $days days.',
      one:
          'Confirm that this donor has donated blood. This cannot be undone. The donor\'s last donation date will update, and they won\'t be eligible to donate again for 1 day.',
    );
    return '$_temp0';
  }

  @override
  String get markDonationConfirm => 'Yes, mark as donated';

  @override
  String get markDonationCancel => 'Cancel';

  @override
  String get markDonationSuccess =>
      'Donation confirmed. Thank you for updating the request.';

  @override
  String get markDonationGapLoadFailed =>
      'Couldn\'t load the donation rest period. Please try again.';

  @override
  String get historyTitle => 'History';

  @override
  String get historyOverviewTitle => 'Donation summary';

  @override
  String get historyTotalDonationsLabel => 'Total donations';

  @override
  String historyDonationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count donations',
      one: '1 donation',
      zero: 'No donations yet',
    );
    return '$_temp0';
  }

  @override
  String historyNextEligibleDate(String date) {
    return 'Next eligible to donate: $date';
  }

  @override
  String get historyOverviewRefreshFailed =>
      'Couldn\'t refresh your donation summary.';

  @override
  String get historySummaryOfflineBanner =>
      'You\'re offline. Showing your last loaded donation summary.';

  @override
  String get historySummaryLoadFailed =>
      'Couldn\'t load your donation summary.';

  @override
  String get historySummaryOffline =>
      'You\'re offline. Reconnect to load your donation summary.';

  @override
  String get historyBecomeDonorTitle => 'Start your donation journey';

  @override
  String get historyBecomeDonorBody =>
      'Register as a donor to track donations and help people nearby.';

  @override
  String get historyBecomeDonorAction => 'Become a donor';

  @override
  String get historyDonorEmptyTitle => 'No donations recorded yet';

  @override
  String get historyDonorEmptyBody =>
      'After a requester confirms your donation, it will appear here so you can keep track.';

  @override
  String get historyMyDonationsTab => 'My donations';

  @override
  String get historyMyRequestsTab => 'My requests';

  @override
  String get historyViewAllDonations => 'View all donations';

  @override
  String get historyDonationsLoadFailed =>
      'Couldn\'t load your donation history.';

  @override
  String get historyDonationsOffline =>
      'You\'re offline. Reconnect to load your donation history.';

  @override
  String get historyDonationsOfflineBanner =>
      'You\'re offline. Showing your last loaded donations.';

  @override
  String get historyDonationsRefreshFailed =>
      'Couldn\'t refresh your donations.';

  @override
  String get historyLoadMoreFailed => 'Couldn\'t load more donations.';

  @override
  String get historyLoadMoreRequests => 'Load more requests';

  @override
  String get historyPendingTitle => 'Waiting for confirmation';

  @override
  String get historyPendingEmptyTitle => 'Nothing waiting for confirmation';

  @override
  String get historyPendingEmptyBody =>
      'Accepted requests appear here until the requester confirms your donation.';

  @override
  String get historyPendingBody =>
      'Accepted. Contact the requester to coordinate your donation.';

  @override
  String historyPendingNeededBy(String date) {
    return 'Needed by $date';
  }

  @override
  String get historyPendingLoadFailed =>
      'Couldn\'t load waiting confirmations.';

  @override
  String get historyPendingOffline =>
      'You\'re offline. Reconnect to see waiting confirmations.';

  @override
  String get historyPendingOfflineBanner =>
      'You\'re offline. Showing your last loaded confirmations.';

  @override
  String get historyPendingRefreshFailed =>
      'Couldn\'t refresh waiting confirmations.';

  @override
  String historyDonatedOn(String date) {
    return 'Donated on $date';
  }

  @override
  String get historyRequestEmptyTitle => 'No completed or closed requests yet';

  @override
  String get historyRequestEmptyBody =>
      'Requests you complete or close will appear here for reference.';

  @override
  String get historyRequestCreateSimilar => 'Create similar request';

  @override
  String get historyRequestsOffline =>
      'You\'re offline. Reconnect to see completed and closed requests.';
}
