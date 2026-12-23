import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ne.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ne'),
  ];

  /// Application display title
  ///
  /// In en, this message translates to:
  /// **'Blood Donor Finder'**
  String get appName;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @nepali.
  ///
  /// In en, this message translates to:
  /// **'नेपाली'**
  String get nepali;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @themeToggle.
  ///
  /// In en, this message translates to:
  /// **'Toggle theme'**
  String get themeToggle;

  /// No description provided for @splashTitle.
  ///
  /// In en, this message translates to:
  /// **'Blood Donor Finder'**
  String get splashTitle;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Calm, fast donor matching across Nepal'**
  String get splashTagline;

  /// No description provided for @splashPrivacyChip.
  ///
  /// In en, this message translates to:
  /// **'Privacy-first • Verified community'**
  String get splashPrivacyChip;

  /// No description provided for @splashEmergencyCaption.
  ///
  /// In en, this message translates to:
  /// **'Emergency? Request takes under 1 minute'**
  String get splashEmergencyCaption;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get languageTitle;

  /// No description provided for @languageTitleSecondary.
  ///
  /// In en, this message translates to:
  /// **'आफ्नो भाषा छान्नुहोस्'**
  String get languageTitleSecondary;

  /// No description provided for @languageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You can switch between English and Nepali anytime in Settings.'**
  String get languageSubtitle;

  /// No description provided for @languageEnglishSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Clear, calm English interface'**
  String get languageEnglishSubtitle;

  /// No description provided for @languageNepaliSubtitle.
  ///
  /// In en, this message translates to:
  /// **'सहज र स्पष्ट नेपाली भाषा'**
  String get languageNepaliSubtitle;

  /// No description provided for @continueInEnglish.
  ///
  /// In en, this message translates to:
  /// **'Continue in English'**
  String get continueInEnglish;

  /// No description provided for @continueInNepali.
  ///
  /// In en, this message translates to:
  /// **'नेपालीमा अगाडि बढ्नुहोस्'**
  String get continueInNepali;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @onboardingTitle1.
  ///
  /// In en, this message translates to:
  /// **'Find compatible donors nearby'**
  String get onboardingTitle1;

  /// No description provided for @onboardingBody1.
  ///
  /// In en, this message translates to:
  /// **'Create an urgent blood request in under one minute and notify verified donors near your hospital.'**
  String get onboardingBody1;

  /// No description provided for @onboardingTitle2.
  ///
  /// In en, this message translates to:
  /// **'Your privacy comes first'**
  String get onboardingTitle2;

  /// No description provided for @onboardingBody2.
  ///
  /// In en, this message translates to:
  /// **'Phone numbers and exact locations are never shown until a donor chooses to accept your request.'**
  String get onboardingBody2;

  /// No description provided for @onboardingTitle3.
  ///
  /// In en, this message translates to:
  /// **'Safe, calm coordination'**
  String get onboardingTitle3;

  /// No description provided for @onboardingBody3.
  ///
  /// In en, this message translates to:
  /// **'Track donor responses live, follow simple safety tips, and keep a clear record of every donation.'**
  String get onboardingBody3;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @emailLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your email'**
  String get emailLoginTitle;

  /// No description provided for @emailLoginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your email and we\'ll send you a 6-digit verification code.'**
  String get emailLoginSubtitle;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get emailLabel;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'name@example.com'**
  String get emailHint;

  /// No description provided for @emailPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Your phone number and location stay private until you accept a request.'**
  String get emailPrivacyNote;

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get sendCode;

  /// No description provided for @otpTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter verification code'**
  String get otpTitle;

  /// No description provided for @otpSentTo.
  ///
  /// In en, this message translates to:
  /// **'Sent to {email}'**
  String otpSentTo(String email);

  /// No description provided for @otpInputLabel.
  ///
  /// In en, this message translates to:
  /// **'6-digit verification code'**
  String get otpInputLabel;

  /// No description provided for @resendInSeconds.
  ///
  /// In en, this message translates to:
  /// **'Resend code in {seconds}s'**
  String resendInSeconds(int seconds);

  /// No description provided for @resendCodePrompt.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t receive the code?'**
  String get resendCodePrompt;

  /// No description provided for @resend.
  ///
  /// In en, this message translates to:
  /// **'Resend'**
  String get resend;

  /// No description provided for @changeEmail.
  ///
  /// In en, this message translates to:
  /// **'Change email'**
  String get changeEmail;

  /// No description provided for @verifyAndContinue.
  ///
  /// In en, this message translates to:
  /// **'Verify & Continue'**
  String get verifyAndContinue;

  /// No description provided for @completeProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Complete Profile'**
  String get completeProfileTitle;

  /// No description provided for @fullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullNameLabel;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneLabel;

  /// No description provided for @phonePrefix.
  ///
  /// In en, this message translates to:
  /// **'+977'**
  String get phonePrefix;

  /// No description provided for @phoneHint.
  ///
  /// In en, this message translates to:
  /// **'98XXXXXXXX'**
  String get phoneHint;

  /// No description provided for @phonePrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Your phone number is shown only to the person you are matched with, after a donor accepts.'**
  String get phonePrivacyNote;

  /// No description provided for @saveAndGoHome.
  ///
  /// In en, this message translates to:
  /// **'Save & Go to Home'**
  String get saveAndGoHome;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logout;

  /// No description provided for @homePlaceholderTitle.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homePlaceholderTitle;

  /// No description provided for @homePlaceholderBody.
  ///
  /// In en, this message translates to:
  /// **'Home will be built in F04.'**
  String get homePlaceholderBody;

  /// No description provided for @errorRequestFull.
  ///
  /// In en, this message translates to:
  /// **'This blood request already has enough donors.'**
  String get errorRequestFull;

  /// No description provided for @errorNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'You are not allowed to perform this action.'**
  String get errorNotAllowed;

  /// No description provided for @errorRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait a moment and try again.'**
  String get errorRateLimited;

  /// No description provided for @errorPhoneRequired.
  ///
  /// In en, this message translates to:
  /// **'A verified phone number is required to continue.'**
  String get errorPhoneRequired;

  /// No description provided for @errorMustBe18.
  ///
  /// In en, this message translates to:
  /// **'You must be at least 18 years old to register as a donor.'**
  String get errorMustBe18;

  /// No description provided for @errorAccountSuspended.
  ///
  /// In en, this message translates to:
  /// **'Your account has been suspended. Please contact support.'**
  String get errorAccountSuspended;

  /// No description provided for @errorRequestClosed.
  ///
  /// In en, this message translates to:
  /// **'This blood request has been closed.'**
  String get errorRequestClosed;

  /// No description provided for @errorInvalidStatus.
  ///
  /// In en, this message translates to:
  /// **'This request cannot be closed with that status.'**
  String get errorInvalidStatus;

  /// No description provided for @errorAlreadyResponded.
  ///
  /// In en, this message translates to:
  /// **'You have already responded to this request.'**
  String get errorAlreadyResponded;

  /// No description provided for @errorInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address.'**
  String get errorInvalidEmail;

  /// No description provided for @errorOtpInvalid.
  ///
  /// In en, this message translates to:
  /// **'That code is incorrect. Please check and try again.'**
  String get errorOtpInvalid;

  /// No description provided for @errorOtpExpired.
  ///
  /// In en, this message translates to:
  /// **'That code has expired. Please request a new code.'**
  String get errorOtpExpired;

  /// No description provided for @errorTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait a moment and try again.'**
  String get errorTooManyRequests;

  /// No description provided for @errorPhoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 10-digit Nepali mobile number starting with 9.'**
  String get errorPhoneInvalid;

  /// No description provided for @errorPhoneTaken.
  ///
  /// In en, this message translates to:
  /// **'This phone number is already linked to another account.'**
  String get errorPhoneTaken;

  /// No description provided for @errorNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your full name.'**
  String get errorNameRequired;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Please check your connection and try again.'**
  String get errorNetwork;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorUnknown;

  /// No description provided for @errorConsentRequired.
  ///
  /// In en, this message translates to:
  /// **'Please confirm that you are 18 or older and consent to receive request alerts.'**
  String get errorConsentRequired;

  /// No description provided for @errorInvalidLocation.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t use that location. Please try again.'**
  String get errorInvalidLocation;

  /// No description provided for @errorInvalidDate.
  ///
  /// In en, this message translates to:
  /// **'Please choose a valid date.'**
  String get errorInvalidDate;

  /// No description provided for @errorDistrictRequired.
  ///
  /// In en, this message translates to:
  /// **'Please choose your district.'**
  String get errorDistrictRequired;

  /// No description provided for @errorNotAuthenticated.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please sign in again.'**
  String get errorNotAuthenticated;

  /// No description provided for @errorLocationServicesDisabled.
  ///
  /// In en, this message translates to:
  /// **'Location services are off. Turn them on and try again.'**
  String get errorLocationServicesDisabled;

  /// No description provided for @errorLocationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission is needed to continue.'**
  String get errorLocationPermissionDenied;

  /// No description provided for @errorLocationPermissionDeniedForever.
  ///
  /// In en, this message translates to:
  /// **'Location permission is blocked. Allow it in app settings and try again.'**
  String get errorLocationPermissionDeniedForever;

  /// No description provided for @errorLocationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t get your location. Check your connection and try again.'**
  String get errorLocationUnavailable;

  /// No description provided for @errorBloodGroupRequired.
  ///
  /// In en, this message translates to:
  /// **'Please choose your blood group.'**
  String get errorBloodGroupRequired;

  /// No description provided for @errorDobRequired.
  ///
  /// In en, this message translates to:
  /// **'Please choose your date of birth.'**
  String get errorDobRequired;

  /// No description provided for @errorLocationRequired.
  ///
  /// In en, this message translates to:
  /// **'Please allow your approximate location to continue.'**
  String get errorLocationRequired;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeTitle;

  /// No description provided for @donorHomeCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Donor profile'**
  String get donorHomeCardTitle;

  /// No description provided for @donorHomeCardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Register as a donor or manage your availability.'**
  String get donorHomeCardSubtitle;

  /// No description provided for @donorProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Donor profile'**
  String get donorProfileTitle;

  /// No description provided for @donorProfileEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t registered as a donor yet'**
  String get donorProfileEmptyTitle;

  /// No description provided for @donorProfileEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Join our verified community and help people nearby find compatible blood when every minute counts.'**
  String get donorProfileEmptyBody;

  /// No description provided for @becomeDonor.
  ///
  /// In en, this message translates to:
  /// **'Become a donor'**
  String get becomeDonor;

  /// No description provided for @donorVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified donor'**
  String get donorVerified;

  /// No description provided for @donorAge.
  ///
  /// In en, this message translates to:
  /// **'Age {age}'**
  String donorAge(int age);

  /// No description provided for @donorAgeLabel.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get donorAgeLabel;

  /// No description provided for @donorBloodGroupLabel.
  ///
  /// In en, this message translates to:
  /// **'Blood group'**
  String get donorBloodGroupLabel;

  /// No description provided for @donorDistrictLabel.
  ///
  /// In en, this message translates to:
  /// **'District'**
  String get donorDistrictLabel;

  /// No description provided for @donorLastDonationLabel.
  ///
  /// In en, this message translates to:
  /// **'Last donation'**
  String get donorLastDonationLabel;

  /// No description provided for @donorNeverDonated.
  ///
  /// In en, this message translates to:
  /// **'Never donated'**
  String get donorNeverDonated;

  /// No description provided for @donorAvailabilityTitle.
  ///
  /// In en, this message translates to:
  /// **'Available to donate'**
  String get donorAvailabilityTitle;

  /// No description provided for @donorAvailabilityOnSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You may receive urgent blood request alerts for your blood group.'**
  String get donorAvailabilityOnSubtitle;

  /// No description provided for @donorAvailabilityOffSubtitle.
  ///
  /// In en, this message translates to:
  /// **'When off, you will not receive requests.'**
  String get donorAvailabilityOffSubtitle;

  /// No description provided for @donorAvailabilityUpdating.
  ///
  /// In en, this message translates to:
  /// **'Updating availability…'**
  String get donorAvailabilityUpdating;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile;

  /// No description provided for @donorProfileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated'**
  String get donorProfileUpdated;

  /// No description provided for @donorPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Only your blood group and approximate area are shared with people who need help. Your phone number and exact location stay private until you accept a request.'**
  String get donorPrivacyNote;

  /// No description provided for @donorSectionDetails.
  ///
  /// In en, this message translates to:
  /// **'Donor details'**
  String get donorSectionDetails;

  /// No description provided for @donorRegisterTitle.
  ///
  /// In en, this message translates to:
  /// **'Become a donor'**
  String get donorRegisterTitle;

  /// No description provided for @donorStepProgress.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String donorStepProgress(int step, int total);

  /// No description provided for @donorStepBloodGroupTitle.
  ///
  /// In en, this message translates to:
  /// **'What is your blood group?'**
  String get donorStepBloodGroupTitle;

  /// No description provided for @donorStepBloodGroupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the blood group written on your donor card or blood test report.'**
  String get donorStepBloodGroupSubtitle;

  /// No description provided for @donorBloodGroupUnknown.
  ///
  /// In en, this message translates to:
  /// **'Not sure? How to find out'**
  String get donorBloodGroupUnknown;

  /// No description provided for @donorBloodGroupHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'How to find your blood group'**
  String get donorBloodGroupHelpTitle;

  /// No description provided for @donorBloodGroupHelpBody.
  ///
  /// In en, this message translates to:
  /// **'Check your blood donor card, a recent blood test report, or ask at any health facility. You can also register after a blood test confirms your group.'**
  String get donorBloodGroupHelpBody;

  /// No description provided for @donorStepDobTitle.
  ///
  /// In en, this message translates to:
  /// **'When were you born?'**
  String get donorStepDobTitle;

  /// No description provided for @donorStepDobSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Donors must be at least 18 years old. Your date of birth is never shown publicly.'**
  String get donorStepDobSubtitle;

  /// No description provided for @donorDobPickerLabel.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get donorDobPickerLabel;

  /// No description provided for @donorDobPick.
  ///
  /// In en, this message translates to:
  /// **'Choose date of birth'**
  String get donorDobPick;

  /// No description provided for @donorStepLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Why we need your approximate location'**
  String get donorStepLocationTitle;

  /// No description provided for @donorStepLocationBody.
  ///
  /// In en, this message translates to:
  /// **'We match you with nearby blood requests using an approximate area of about 1 km. Your exact GPS location is never shown before you accept a request.'**
  String get donorStepLocationBody;

  /// No description provided for @donorLocationPrivacyPoint1.
  ///
  /// In en, this message translates to:
  /// **'We round your coordinates to two decimal places.'**
  String get donorLocationPrivacyPoint1;

  /// No description provided for @donorLocationPrivacyPoint2.
  ///
  /// In en, this message translates to:
  /// **'Your phone number and exact location stay private.'**
  String get donorLocationPrivacyPoint2;

  /// No description provided for @donorLocationAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow approximate location'**
  String get donorLocationAllow;

  /// No description provided for @donorLocationFinding.
  ///
  /// In en, this message translates to:
  /// **'Finding your approximate location…'**
  String get donorLocationFinding;

  /// No description provided for @donorLocationFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Approximate location saved'**
  String get donorLocationFoundTitle;

  /// No description provided for @donorLocationFoundBody.
  ///
  /// In en, this message translates to:
  /// **'We\'ll use your district and approximate area to match nearby requests.'**
  String get donorLocationFoundBody;

  /// No description provided for @donorLocationUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update location'**
  String get donorLocationUpdate;

  /// No description provided for @donorLocationServicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn on location services'**
  String get donorLocationServicesTitle;

  /// No description provided for @donorLocationServicesBody.
  ///
  /// In en, this message translates to:
  /// **'Location is turned off on this device. Turn it on to continue, or try again.'**
  String get donorLocationServicesBody;

  /// No description provided for @donorLocationDeniedTitle.
  ///
  /// In en, this message translates to:
  /// **'Location permission needed'**
  String get donorLocationDeniedTitle;

  /// No description provided for @donorLocationDeniedBody.
  ///
  /// In en, this message translates to:
  /// **'We only use your approximate location to find nearby blood requests. Please allow location access to continue.'**
  String get donorLocationDeniedBody;

  /// No description provided for @donorLocationDeniedForeverTitle.
  ///
  /// In en, this message translates to:
  /// **'Location permission is blocked'**
  String get donorLocationDeniedForeverTitle;

  /// No description provided for @donorLocationDeniedForeverBody.
  ///
  /// In en, this message translates to:
  /// **'Allow location access for Blood Donor Finder in your device settings, then try again.'**
  String get donorLocationDeniedForeverBody;

  /// No description provided for @donorLocationUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t find your location'**
  String get donorLocationUnavailableTitle;

  /// No description provided for @donorLocationUnavailableBody.
  ///
  /// In en, this message translates to:
  /// **'Check that location is on and you have a connection, then try again.'**
  String get donorLocationUnavailableBody;

  /// No description provided for @donorTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get donorTryAgain;

  /// No description provided for @donorOpenLocationSettings.
  ///
  /// In en, this message translates to:
  /// **'Open location settings'**
  String get donorOpenLocationSettings;

  /// No description provided for @donorOpenAppSettings.
  ///
  /// In en, this message translates to:
  /// **'Open app settings'**
  String get donorOpenAppSettings;

  /// No description provided for @donorStepDistrictTitle.
  ///
  /// In en, this message translates to:
  /// **'Which district do you live in?'**
  String get donorStepDistrictTitle;

  /// No description provided for @donorStepDistrictSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the district where you can donate. We use it to match you with nearby requests.'**
  String get donorStepDistrictSubtitle;

  /// No description provided for @donorDistrictSelect.
  ///
  /// In en, this message translates to:
  /// **'Choose district'**
  String get donorDistrictSelect;

  /// No description provided for @donorDistrictSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search district'**
  String get donorDistrictSearchHint;

  /// No description provided for @donorDistrictNoResults.
  ///
  /// In en, this message translates to:
  /// **'No districts found'**
  String get donorDistrictNoResults;

  /// No description provided for @donorDistrictSearchClear.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get donorDistrictSearchClear;

  /// No description provided for @donorStepLastDonationTitle.
  ///
  /// In en, this message translates to:
  /// **'When did you last donate blood?'**
  String get donorStepLastDonationTitle;

  /// No description provided for @donorStepLastDonationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'This is optional. It helps us show a more accurate availability window.'**
  String get donorStepLastDonationSubtitle;

  /// No description provided for @donorLastDonationPick.
  ///
  /// In en, this message translates to:
  /// **'Choose last donation date'**
  String get donorLastDonationPick;

  /// No description provided for @donorLastDonationNone.
  ///
  /// In en, this message translates to:
  /// **'I have never donated blood'**
  String get donorLastDonationNone;

  /// No description provided for @donorStepConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Review and register'**
  String get donorStepConsentTitle;

  /// No description provided for @donorStepConsentSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Check your details and confirm before joining the donor list.'**
  String get donorStepConsentSubtitle;

  /// No description provided for @donorSummaryLocation.
  ///
  /// In en, this message translates to:
  /// **'Approximate location'**
  String get donorSummaryLocation;

  /// No description provided for @donorSummaryLocationSet.
  ///
  /// In en, this message translates to:
  /// **'Set (within about 1 km)'**
  String get donorSummaryLocationSet;

  /// No description provided for @donorSummaryLocationMissing.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get donorSummaryLocationMissing;

  /// No description provided for @donorConsentText.
  ///
  /// In en, this message translates to:
  /// **'I am 18 years or older and consent to receive urgent blood request alerts when I am available.'**
  String get donorConsentText;

  /// No description provided for @donorPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get donorPrivacyPolicy;

  /// No description provided for @donorTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of Use'**
  String get donorTerms;

  /// No description provided for @donorLegalPlaceholderTitle.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get donorLegalPlaceholderTitle;

  /// No description provided for @donorLegalPlaceholderBody.
  ///
  /// In en, this message translates to:
  /// **'This document will be available in the app soon.'**
  String get donorLegalPlaceholderBody;

  /// No description provided for @donorRegisterButton.
  ///
  /// In en, this message translates to:
  /// **'Register as a donor'**
  String get donorRegisterButton;

  /// No description provided for @donorPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get donorPrevious;

  /// No description provided for @donorLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave donor registration?'**
  String get donorLeaveTitle;

  /// No description provided for @donorLeaveBody.
  ///
  /// In en, this message translates to:
  /// **'Your progress won\'t be saved if you leave now.'**
  String get donorLeaveBody;

  /// No description provided for @donorStay.
  ///
  /// In en, this message translates to:
  /// **'Keep going'**
  String get donorStay;

  /// No description provided for @donorLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get donorLeave;

  /// No description provided for @editDonorTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit donor profile'**
  String get editDonorTitle;

  /// No description provided for @editDonorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Keep your details up to date so we can match you with the right requests.'**
  String get editDonorSubtitle;

  /// No description provided for @editDonorBloodGroupChangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Change your blood group?'**
  String get editDonorBloodGroupChangeTitle;

  /// No description provided for @editDonorBloodGroupChangeBody.
  ///
  /// In en, this message translates to:
  /// **'Your blood group is used to match compatible requests. Make sure the new group is confirmed by a blood test or donor card.'**
  String get editDonorBloodGroupChangeBody;

  /// No description provided for @editDonorBloodGroupChangeConfirm.
  ///
  /// In en, this message translates to:
  /// **'Change blood group'**
  String get editDonorBloodGroupChangeConfirm;

  /// No description provided for @editDonorLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Approximate location'**
  String get editDonorLocationTitle;

  /// No description provided for @editDonorLocationSet.
  ///
  /// In en, this message translates to:
  /// **'Location set'**
  String get editDonorLocationSet;

  /// No description provided for @editDonorLocationNotSet.
  ///
  /// In en, this message translates to:
  /// **'No location saved yet. Update your location before saving.'**
  String get editDonorLocationNotSet;

  /// No description provided for @editDonorUpdateLocation.
  ///
  /// In en, this message translates to:
  /// **'Update my location'**
  String get editDonorUpdateLocation;

  /// No description provided for @editDonorSave.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get editDonorSave;

  /// No description provided for @editDonorNoProfile.
  ///
  /// In en, this message translates to:
  /// **'Donor profile not found.'**
  String get editDonorNoProfile;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navRequests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get navRequests;

  /// No description provided for @navHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get navHistory;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @homeGreetingGeneric.
  ///
  /// In en, this message translates to:
  /// **'Namaste'**
  String get homeGreetingGeneric;

  /// No description provided for @homeGreetingName.
  ///
  /// In en, this message translates to:
  /// **'Namaste, {name}'**
  String homeGreetingName(String name);

  /// No description provided for @homeSubtitleFindDonors.
  ///
  /// In en, this message translates to:
  /// **'Find donors near you'**
  String get homeSubtitleFindDonors;

  /// No description provided for @homeDonorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{district} • {bloodGroup}'**
  String homeDonorSubtitle(String district, String bloodGroup);

  /// No description provided for @homeNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get homeNotifications;

  /// No description provided for @homeLanguageToggleTooltip.
  ///
  /// In en, this message translates to:
  /// **'Change language'**
  String get homeLanguageToggleTooltip;

  /// No description provided for @languageShortNepali.
  ///
  /// In en, this message translates to:
  /// **'नेपाली'**
  String get languageShortNepali;

  /// No description provided for @languageShortEnglish.
  ///
  /// In en, this message translates to:
  /// **'EN'**
  String get languageShortEnglish;

  /// No description provided for @homeRequestBloodTitle.
  ///
  /// In en, this message translates to:
  /// **'Request Blood'**
  String get homeRequestBloodTitle;

  /// No description provided for @homeRequestBloodSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Takes under 1 minute'**
  String get homeRequestBloodSubtitle;

  /// No description provided for @homeNearbyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nearby urgent requests'**
  String get homeNearbyTitle;

  /// No description provided for @homeViewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get homeViewAll;

  /// No description provided for @homeAvailabilityPausedTitle.
  ///
  /// In en, this message translates to:
  /// **'Unavailable right now'**
  String get homeAvailabilityPausedTitle;

  /// No description provided for @homeAvailabilityToggleLabel.
  ///
  /// In en, this message translates to:
  /// **'Toggle availability'**
  String get homeAvailabilityToggleLabel;

  /// No description provided for @homeCouldNotLoadProfile.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your donor profile'**
  String get homeCouldNotLoadProfile;

  /// No description provided for @homeCouldNotLoadEligibility.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t check eligibility'**
  String get homeCouldNotLoadEligibility;

  /// No description provided for @homeCouldNotLoadYourRequests.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your requests'**
  String get homeCouldNotLoadYourRequests;

  /// No description provided for @homeEligibilityCanDonateNow.
  ///
  /// In en, this message translates to:
  /// **'You\'re eligible to donate now'**
  String get homeEligibilityCanDonateNow;

  /// No description provided for @homeEligibilityInDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Eligible to donate in 1 day} other{Eligible to donate in {days} days}}'**
  String homeEligibilityInDays(int days);

  /// No description provided for @homeBecomeDonorTitle.
  ///
  /// In en, this message translates to:
  /// **'Become a donor'**
  String get homeBecomeDonorTitle;

  /// No description provided for @homeBecomeDonorBody.
  ///
  /// In en, this message translates to:
  /// **'Register to help people nearby find compatible blood.'**
  String get homeBecomeDonorBody;

  /// No description provided for @homeMyRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your open requests'**
  String get homeMyRequestsTitle;

  /// No description provided for @homeMyRequestsUnits.
  ///
  /// In en, this message translates to:
  /// **'{units, plural, =1{1 unit} other{{units} units}}'**
  String homeMyRequestsUnits(int units);

  /// No description provided for @offlineTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline'**
  String get offlineTitle;

  /// No description provided for @offlineBody.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get offlineBody;

  /// No description provided for @retryConnection.
  ///
  /// In en, this message translates to:
  /// **'Retry connection'**
  String get retryConnection;

  /// No description provided for @neededByDateTime.
  ///
  /// In en, this message translates to:
  /// **'Needed by {dateTime}'**
  String neededByDateTime(String dateTime);

  /// No description provided for @nearbyRadiusLabel.
  ///
  /// In en, this message translates to:
  /// **'Search radius'**
  String get nearbyRadiusLabel;

  /// No description provided for @nearbyRadiusOption.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String nearbyRadiusOption(int km);

  /// No description provided for @nearbyFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get nearbyFilterAll;

  /// No description provided for @nearbyFilterUrgent.
  ///
  /// In en, this message translates to:
  /// **'Urgent & critical'**
  String get nearbyFilterUrgent;

  /// No description provided for @nearbyFilterCanDonate.
  ///
  /// In en, this message translates to:
  /// **'Can donate to'**
  String get nearbyFilterCanDonate;

  /// No description provided for @nearbyLocationExplanationTitle.
  ///
  /// In en, this message translates to:
  /// **'Find requests near you'**
  String get nearbyLocationExplanationTitle;

  /// No description provided for @nearbyLocationExplanationBody.
  ///
  /// In en, this message translates to:
  /// **'Allow location access to see nearby blood requests. Your approximate location is only used to sort requests by distance and is never shown to others.'**
  String get nearbyLocationExplanationBody;

  /// No description provided for @nearbyUseMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my location'**
  String get nearbyUseMyLocation;

  /// No description provided for @nearbyViewDetails.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get nearbyViewDetails;

  /// No description provided for @nearbyDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Request details'**
  String get nearbyDetailsTitle;

  /// No description provided for @nearbyDetailHospital.
  ///
  /// In en, this message translates to:
  /// **'Hospital'**
  String get nearbyDetailHospital;

  /// No description provided for @nearbyDetailBloodGroup.
  ///
  /// In en, this message translates to:
  /// **'Blood group needed'**
  String get nearbyDetailBloodGroup;

  /// No description provided for @nearbyDetailUrgency.
  ///
  /// In en, this message translates to:
  /// **'Urgency'**
  String get nearbyDetailUrgency;

  /// No description provided for @nearbyDetailNeededBy.
  ///
  /// In en, this message translates to:
  /// **'Needed by'**
  String get nearbyDetailNeededBy;

  /// No description provided for @nearbyDetailDistance.
  ///
  /// In en, this message translates to:
  /// **'Approx. distance'**
  String get nearbyDetailDistance;

  /// No description provided for @nearbyDistanceValue.
  ///
  /// In en, this message translates to:
  /// **'{distance} km'**
  String nearbyDistanceValue(String distance);

  /// No description provided for @nearbyDistanceAway.
  ///
  /// In en, this message translates to:
  /// **'Approx. {distance} km away'**
  String nearbyDistanceAway(String distance);

  /// No description provided for @urgencyNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get urgencyNormal;

  /// No description provided for @urgencyUrgent.
  ///
  /// In en, this message translates to:
  /// **'Urgent'**
  String get urgencyUrgent;

  /// No description provided for @urgencyCritical.
  ///
  /// In en, this message translates to:
  /// **'Critical'**
  String get urgencyCritical;

  /// No description provided for @nearbyYouCanHelp.
  ///
  /// In en, this message translates to:
  /// **'You can help'**
  String get nearbyYouCanHelp;

  /// No description provided for @nearbyEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'All nearby requests are covered'**
  String get nearbyEmptyTitle;

  /// No description provided for @nearbyEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'No open requests near you right now. We\'ll let you know if someone needs your help.'**
  String get nearbyEmptyBody;

  /// No description provided for @nearbyFilterEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No requests match this filter'**
  String get nearbyFilterEmptyTitle;

  /// No description provided for @nearbyFilterEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Try another filter to see nearby requests.'**
  String get nearbyFilterEmptyBody;

  /// No description provided for @nearbyClearFilter.
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get nearbyClearFilter;

  /// No description provided for @nearbyErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load nearby requests'**
  String get nearbyErrorTitle;

  /// No description provided for @nearbyErrorBody.
  ///
  /// In en, this message translates to:
  /// **'Please check your connection and try again.'**
  String get nearbyErrorBody;

  /// No description provided for @nearbyOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline'**
  String get nearbyOfflineTitle;

  /// No description provided for @nearbyOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'Live donor requests need an internet connection. Reconnect to see updates.'**
  String get nearbyOfflineBody;

  /// No description provided for @nearbyRetryConnection.
  ///
  /// In en, this message translates to:
  /// **'Retry connection'**
  String get nearbyRetryConnection;

  /// No description provided for @nearbyRequestUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This request is no longer available.'**
  String get nearbyRequestUnavailable;

  /// No description provided for @profileTabTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTabTitle;

  /// No description provided for @profileFallbackName.
  ///
  /// In en, this message translates to:
  /// **'Your account'**
  String get profileFallbackName;

  /// No description provided for @profileAccountSection.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get profileAccountSection;

  /// No description provided for @profileEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get profileEmailLabel;

  /// No description provided for @profilePhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get profilePhoneLabel;

  /// No description provided for @profileNotAdded.
  ///
  /// In en, this message translates to:
  /// **'Not added'**
  String get profileNotAdded;

  /// No description provided for @profileDonorCardTitle.
  ///
  /// In en, this message translates to:
  /// **'My donor profile'**
  String get profileDonorCardTitle;

  /// No description provided for @profileDonorCardEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Become a donor'**
  String get profileDonorCardEmptyTitle;

  /// No description provided for @profileDonorCardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Register as a donor or manage your availability.'**
  String get profileDonorCardSubtitle;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @requestsPlaceholderBody.
  ///
  /// In en, this message translates to:
  /// **'Blood request details and responses are coming in a future update.'**
  String get requestsPlaceholderBody;

  /// No description provided for @historyPlaceholderBody.
  ///
  /// In en, this message translates to:
  /// **'Your donation and request history will appear here soon.'**
  String get historyPlaceholderBody;

  /// No description provided for @notificationsPlaceholderBody.
  ///
  /// In en, this message translates to:
  /// **'Request alerts and updates will appear here soon.'**
  String get notificationsPlaceholderBody;

  /// No description provided for @newRequestPlaceholderBody.
  ///
  /// In en, this message translates to:
  /// **'Creating a blood request is coming in a future update.'**
  String get newRequestPlaceholderBody;

  /// No description provided for @requestNewTitle.
  ///
  /// In en, this message translates to:
  /// **'Request blood'**
  String get requestNewTitle;

  /// No description provided for @requestNewSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tell us what is needed. Nearby donors will be alerted.'**
  String get requestNewSubtitle;

  /// No description provided for @requestStepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of 2'**
  String requestStepOf(int step);

  /// No description provided for @requestBloodGroupLabel.
  ///
  /// In en, this message translates to:
  /// **'Blood group needed'**
  String get requestBloodGroupLabel;

  /// No description provided for @requestUnitsLabel.
  ///
  /// In en, this message translates to:
  /// **'Units needed'**
  String get requestUnitsLabel;

  /// No description provided for @requestUnitsValue.
  ///
  /// In en, this message translates to:
  /// **'{units, plural, =1{1 unit} other{{units} units}}'**
  String requestUnitsValue(int units);

  /// No description provided for @requestUnitsDecrease.
  ///
  /// In en, this message translates to:
  /// **'Decrease units'**
  String get requestUnitsDecrease;

  /// No description provided for @requestUnitsIncrease.
  ///
  /// In en, this message translates to:
  /// **'Increase units'**
  String get requestUnitsIncrease;

  /// No description provided for @requestHospitalLabel.
  ///
  /// In en, this message translates to:
  /// **'Hospital'**
  String get requestHospitalLabel;

  /// No description provided for @requestHospitalHint.
  ///
  /// In en, this message translates to:
  /// **'Search or enter the hospital name'**
  String get requestHospitalHint;

  /// No description provided for @requestRecentHospitals.
  ///
  /// In en, this message translates to:
  /// **'Recent hospitals'**
  String get requestRecentHospitals;

  /// No description provided for @requestMapSelect.
  ///
  /// In en, this message translates to:
  /// **'Choose hospital location'**
  String get requestMapSelect;

  /// No description provided for @requestMapChange.
  ///
  /// In en, this message translates to:
  /// **'Change location'**
  String get requestMapChange;

  /// No description provided for @requestMapSelected.
  ///
  /// In en, this message translates to:
  /// **'Hospital location selected'**
  String get requestMapSelected;

  /// No description provided for @requestNeededByLabel.
  ///
  /// In en, this message translates to:
  /// **'Needed by'**
  String get requestNeededByLabel;

  /// No description provided for @requestPresetWithin3Hours.
  ///
  /// In en, this message translates to:
  /// **'Within 3 hours'**
  String get requestPresetWithin3Hours;

  /// No description provided for @requestPresetToday.
  ///
  /// In en, this message translates to:
  /// **'Today, 6 PM'**
  String get requestPresetToday;

  /// No description provided for @requestPresetTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow, 9 AM'**
  String get requestPresetTomorrow;

  /// No description provided for @requestPresetCustom.
  ///
  /// In en, this message translates to:
  /// **'Pick date & time'**
  String get requestPresetCustom;

  /// No description provided for @requestUrgencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Urgency'**
  String get requestUrgencyLabel;

  /// No description provided for @requestUrgencyNormalHint.
  ///
  /// In en, this message translates to:
  /// **'Within a day or two'**
  String get requestUrgencyNormalHint;

  /// No description provided for @requestUrgencyUrgentHint.
  ///
  /// In en, this message translates to:
  /// **'Needed within hours'**
  String get requestUrgencyUrgentHint;

  /// No description provided for @requestUrgencyCriticalHint.
  ///
  /// In en, this message translates to:
  /// **'Life-threatening, act now'**
  String get requestUrgencyCriticalHint;

  /// No description provided for @requestNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note for donors (optional)'**
  String get requestNoteLabel;

  /// No description provided for @requestNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Ward, entrance, or other helpful details. Don\'t include phone numbers.'**
  String get requestNoteHint;

  /// No description provided for @requestNotePrivacyWarning.
  ///
  /// In en, this message translates to:
  /// **'Please remove phone numbers or personal details from the note.'**
  String get requestNotePrivacyWarning;

  /// No description provided for @requestReviewButton.
  ///
  /// In en, this message translates to:
  /// **'Review request'**
  String get requestReviewButton;

  /// No description provided for @requestLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this request?'**
  String get requestLeaveTitle;

  /// No description provided for @requestLeaveBody.
  ///
  /// In en, this message translates to:
  /// **'Your details won\'t be saved.'**
  String get requestLeaveBody;

  /// No description provided for @requestKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get requestKeepEditing;

  /// No description provided for @requestDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get requestDiscard;

  /// No description provided for @requestDuplicateTitle.
  ///
  /// In en, this message translates to:
  /// **'You already have an open request'**
  String get requestDuplicateTitle;

  /// No description provided for @requestDuplicateBody.
  ///
  /// In en, this message translates to:
  /// **'You can still send this request. Donors may see both requests.'**
  String get requestDuplicateBody;

  /// No description provided for @requestSendAnyway.
  ///
  /// In en, this message translates to:
  /// **'Send anyway'**
  String get requestSendAnyway;

  /// No description provided for @requestCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get requestCancel;

  /// No description provided for @requestOffline.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Reconnect to send this request.'**
  String get requestOffline;

  /// No description provided for @requestSubmitFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send your request. Please try again.'**
  String get requestSubmitFailed;

  /// No description provided for @requestReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Review request'**
  String get requestReviewTitle;

  /// No description provided for @requestReviewSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Check the details before alerting donors.'**
  String get requestReviewSubtitle;

  /// No description provided for @requestReviewBloodGroup.
  ///
  /// In en, this message translates to:
  /// **'Blood group'**
  String get requestReviewBloodGroup;

  /// No description provided for @requestReviewUnits.
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get requestReviewUnits;

  /// No description provided for @requestReviewHospital.
  ///
  /// In en, this message translates to:
  /// **'Hospital'**
  String get requestReviewHospital;

  /// No description provided for @requestReviewLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get requestReviewLocation;

  /// No description provided for @requestReviewNeededBy.
  ///
  /// In en, this message translates to:
  /// **'Needed by'**
  String get requestReviewNeededBy;

  /// No description provided for @requestReviewUrgency.
  ///
  /// In en, this message translates to:
  /// **'Urgency'**
  String get requestReviewUrgency;

  /// No description provided for @requestReviewNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get requestReviewNote;

  /// No description provided for @requestReviewNoNote.
  ///
  /// In en, this message translates to:
  /// **'No note added'**
  String get requestReviewNoNote;

  /// No description provided for @requestReviewEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get requestReviewEdit;

  /// No description provided for @requestReviewPhoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Your phone number'**
  String get requestReviewPhoneTitle;

  /// No description provided for @requestReviewPhonePrivacy.
  ///
  /// In en, this message translates to:
  /// **'Shared only with donors who accept.'**
  String get requestReviewPhonePrivacy;

  /// No description provided for @requestReviewChangePhone.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get requestReviewChangePhone;

  /// No description provided for @requestReviewNotice.
  ///
  /// In en, this message translates to:
  /// **'We\'ll alert compatible donors near the hospital. This does not guarantee a donor.'**
  String get requestReviewNotice;

  /// No description provided for @requestSendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get requestSendRequest;

  /// No description provided for @requestSending.
  ///
  /// In en, this message translates to:
  /// **'Sending request…'**
  String get requestSending;

  /// No description provided for @requestSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Request sent'**
  String get requestSuccessTitle;

  /// No description provided for @requestSuccessBody.
  ///
  /// In en, this message translates to:
  /// **'We\'re alerting compatible donors near the hospital. You can track responses from Home.'**
  String get requestSuccessBody;

  /// No description provided for @requestViewRequest.
  ///
  /// In en, this message translates to:
  /// **'View request'**
  String get requestViewRequest;

  /// No description provided for @requestBackHome.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get requestBackHome;

  /// No description provided for @requestPlaceholderTitle.
  ///
  /// In en, this message translates to:
  /// **'Request details'**
  String get requestPlaceholderTitle;

  /// No description provided for @requestPlaceholderBody.
  ///
  /// In en, this message translates to:
  /// **'Responses and donor matches for this request are coming in a future update.'**
  String get requestPlaceholderBody;

  /// No description provided for @requestMapTitle.
  ///
  /// In en, this message translates to:
  /// **'Hospital location'**
  String get requestMapTitle;

  /// No description provided for @requestMapInstructions.
  ///
  /// In en, this message translates to:
  /// **'Drag the map so the pin sits on the hospital entrance.'**
  String get requestMapInstructions;

  /// No description provided for @requestMapUseCurrent.
  ///
  /// In en, this message translates to:
  /// **'Use my location'**
  String get requestMapUseCurrent;

  /// No description provided for @requestMapConfirm.
  ///
  /// In en, this message translates to:
  /// **'Use this location'**
  String get requestMapConfirm;

  /// No description provided for @requestMapLocating.
  ///
  /// In en, this message translates to:
  /// **'Finding your location…'**
  String get requestMapLocating;

  /// No description provided for @requestMapPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Location permission needed'**
  String get requestMapPermissionTitle;

  /// No description provided for @requestMapPermissionBody.
  ///
  /// In en, this message translates to:
  /// **'Allow location access to center the map on you. You can also drag the map and place the pin manually.'**
  String get requestMapPermissionBody;

  /// No description provided for @requestMapServicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn on location services'**
  String get requestMapServicesTitle;

  /// No description provided for @requestMapServicesBody.
  ///
  /// In en, this message translates to:
  /// **'Location is off. You can still choose the hospital by dragging the map.'**
  String get requestMapServicesBody;

  /// No description provided for @requestMapUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t get your location. Drag the map to choose the hospital.'**
  String get requestMapUnavailable;

  /// No description provided for @requestMapOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get requestMapOpenSettings;

  /// No description provided for @requestMapTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get requestMapTryAgain;

  /// No description provided for @requestMapBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get requestMapBack;

  /// No description provided for @requestPhoneMissing.
  ///
  /// In en, this message translates to:
  /// **'Add a phone number so donors can reach you.'**
  String get requestPhoneMissing;

  /// No description provided for @requestAddPhone.
  ///
  /// In en, this message translates to:
  /// **'Add phone number'**
  String get requestAddPhone;

  /// No description provided for @completeProfileEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit phone number'**
  String get completeProfileEditTitle;

  /// No description provided for @completeProfileSavePhone.
  ///
  /// In en, this message translates to:
  /// **'Save phone number'**
  String get completeProfileSavePhone;

  /// No description provided for @errorInvalidUnits.
  ///
  /// In en, this message translates to:
  /// **'Choose between 1 and 10 units.'**
  String get errorInvalidUnits;

  /// No description provided for @errorHospitalRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the hospital name.'**
  String get errorHospitalRequired;

  /// No description provided for @errorInvalidHospitalName.
  ///
  /// In en, this message translates to:
  /// **'Hospital name must be 2–100 characters.'**
  String get errorInvalidHospitalName;

  /// No description provided for @errorNeededByRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose when the blood is needed.'**
  String get errorNeededByRequired;

  /// No description provided for @errorNeededByTooSoon.
  ///
  /// In en, this message translates to:
  /// **'Choose a time at least 15 minutes from now.'**
  String get errorNeededByTooSoon;

  /// No description provided for @errorNeededByTooFar.
  ///
  /// In en, this message translates to:
  /// **'Choose a time within the next 7 days.'**
  String get errorNeededByTooFar;

  /// No description provided for @errorNoteTooLong.
  ///
  /// In en, this message translates to:
  /// **'Keep the note under 200 characters.'**
  String get errorNoteTooLong;

  /// No description provided for @errorHospitalLocationRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose the hospital location on the map.'**
  String get errorHospitalLocationRequired;

  /// No description provided for @searchingTitle.
  ///
  /// In en, this message translates to:
  /// **'Searching donors'**
  String get searchingTitle;

  /// No description provided for @searchingLoading.
  ///
  /// In en, this message translates to:
  /// **'Checking for donors near the hospital…'**
  String get searchingLoading;

  /// No description provided for @searchingRadarLabel.
  ///
  /// In en, this message translates to:
  /// **'Searching for compatible donors'**
  String get searchingRadarLabel;

  /// No description provided for @searchingHeroSearching.
  ///
  /// In en, this message translates to:
  /// **'Searching for donors'**
  String get searchingHeroSearching;

  /// No description provided for @searchingHeroResponding.
  ///
  /// In en, this message translates to:
  /// **'Donors are responding'**
  String get searchingHeroResponding;

  /// No description provided for @searchingHeroEnoughAccepted.
  ///
  /// In en, this message translates to:
  /// **'Enough donors accepted'**
  String get searchingHeroEnoughAccepted;

  /// No description provided for @searchingHeroFulfilled.
  ///
  /// In en, this message translates to:
  /// **'Request fulfilled'**
  String get searchingHeroFulfilled;

  /// No description provided for @searchingHeroCancelled.
  ///
  /// In en, this message translates to:
  /// **'Request cancelled'**
  String get searchingHeroCancelled;

  /// No description provided for @searchingHeroExpired.
  ///
  /// In en, this message translates to:
  /// **'Request expired'**
  String get searchingHeroExpired;

  /// No description provided for @searchingHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We\'re alerting compatible {bloodGroup} donors within {radius} km of {hospital}.'**
  String searchingHeroSubtitle(
    Object bloodGroup,
    Object hospital,
    Object radius,
  );

  /// No description provided for @searchingHeroSubtitleEnough.
  ///
  /// In en, this message translates to:
  /// **'You have enough accepted donors for this request.'**
  String get searchingHeroSubtitleEnough;

  /// No description provided for @searchingFulfilledBody.
  ///
  /// In en, this message translates to:
  /// **'Enough donors accepted. View them to coordinate the donation.'**
  String get searchingFulfilledBody;

  /// No description provided for @searchingCancelledBody.
  ///
  /// In en, this message translates to:
  /// **'Donors can no longer see or respond to this request.'**
  String get searchingCancelledBody;

  /// No description provided for @searchingExpiredBody.
  ///
  /// In en, this message translates to:
  /// **'This request is no longer active. Create a new one if blood is still needed.'**
  String get searchingExpiredBody;

  /// No description provided for @searchingLoadFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this request'**
  String get searchingLoadFailedTitle;

  /// No description provided for @searchingNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Request not found'**
  String get searchingNotFoundTitle;

  /// No description provided for @searchingNotFoundBody.
  ///
  /// In en, this message translates to:
  /// **'This request may have been removed, or you don\'t have access to it.'**
  String get searchingNotFoundBody;

  /// No description provided for @searchingOfflineBanner.
  ///
  /// In en, this message translates to:
  /// **'Offline — showing last updated {time}'**
  String searchingOfflineBanner(Object time);

  /// No description provided for @searchingRefreshFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t refresh. Showing the latest data.'**
  String get searchingRefreshFailed;

  /// No description provided for @searchingLiveCounts.
  ///
  /// In en, this message translates to:
  /// **'Live responses'**
  String get searchingLiveCounts;

  /// No description provided for @searchingStatNotified.
  ///
  /// In en, this message translates to:
  /// **'Notified'**
  String get searchingStatNotified;

  /// No description provided for @searchingStatAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get searchingStatAccepted;

  /// No description provided for @searchingStatDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get searchingStatDeclined;

  /// No description provided for @searchingAcceptedProgress.
  ///
  /// In en, this message translates to:
  /// **'{accepted} of {units} units accepted'**
  String searchingAcceptedProgress(Object accepted, Object units);

  /// No description provided for @searchingAreaTitle.
  ///
  /// In en, this message translates to:
  /// **'Search area'**
  String get searchingAreaTitle;

  /// No description provided for @searchingRadiusValue.
  ///
  /// In en, this message translates to:
  /// **'Within {radius} km'**
  String searchingRadiusValue(Object radius);

  /// No description provided for @searchingRadiusHint.
  ///
  /// In en, this message translates to:
  /// **'We\'ll widen the search up to {maxRadius} km if needed.'**
  String searchingRadiusHint(Object maxRadius);

  /// No description provided for @searchingNextBatchIn.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =1{Next batch in 1 minute} other{Next batch in {minutes} minutes}}'**
  String searchingNextBatchIn(num minutes);

  /// No description provided for @searchingNextBatchSoon.
  ///
  /// In en, this message translates to:
  /// **'Next batch starting soon'**
  String get searchingNextBatchSoon;

  /// No description provided for @searchingExpiresIn.
  ///
  /// In en, this message translates to:
  /// **'Expires in {duration}'**
  String searchingExpiresIn(Object duration);

  /// No description provided for @searchingExpiresSoon.
  ///
  /// In en, this message translates to:
  /// **'Expires soon'**
  String get searchingExpiresSoon;

  /// No description provided for @searchingDurationHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours, plural, =1{1 hour} other{{hours} hours}} {minutes, plural, =1{1 minute} other{{minutes} minutes}}'**
  String searchingDurationHoursMinutes(num hours, num minutes);

  /// No description provided for @searchingDurationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =1{1 minute} other{{minutes} minutes}}'**
  String searchingDurationMinutes(num minutes);

  /// No description provided for @searchingAcceptedTitle.
  ///
  /// In en, this message translates to:
  /// **'Donors accepted'**
  String get searchingAcceptedTitle;

  /// No description provided for @searchingAcceptedTitleEnough.
  ///
  /// In en, this message translates to:
  /// **'Enough donors accepted'**
  String get searchingAcceptedTitleEnough;

  /// No description provided for @searchingAcceptedBody.
  ///
  /// In en, this message translates to:
  /// **'They\'re ready to donate. Open the request to view accepted donors.'**
  String get searchingAcceptedBody;

  /// No description provided for @searchingViewDonors.
  ///
  /// In en, this message translates to:
  /// **'View donors'**
  String get searchingViewDonors;

  /// No description provided for @searchingNoDonorsTitle.
  ///
  /// In en, this message translates to:
  /// **'No donors found nearby yet'**
  String get searchingNoDonorsTitle;

  /// No description provided for @searchingNoDonorsBody.
  ///
  /// In en, this message translates to:
  /// **'We\'ll keep checking as donors register and widen the area. You can also:'**
  String get searchingNoDonorsBody;

  /// No description provided for @searchingTipShare.
  ///
  /// In en, this message translates to:
  /// **'Share your request with people you trust.'**
  String get searchingTipShare;

  /// No description provided for @searchingTipReachable.
  ///
  /// In en, this message translates to:
  /// **'Keep your phone nearby so you can respond quickly.'**
  String get searchingTipReachable;

  /// No description provided for @searchingTipExpand.
  ///
  /// In en, this message translates to:
  /// **'Check back soon — the search area widens automatically.'**
  String get searchingTipExpand;

  /// No description provided for @searchingShare.
  ///
  /// In en, this message translates to:
  /// **'Share request'**
  String get searchingShare;

  /// No description provided for @searchingShareSubject.
  ///
  /// In en, this message translates to:
  /// **'Blood request'**
  String get searchingShareSubject;

  /// No description provided for @searchingShareFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open sharing. Please try again.'**
  String get searchingShareFailed;

  /// No description provided for @searchingCancelRequest.
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get searchingCancelRequest;

  /// No description provided for @searchingCancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this request?'**
  String get searchingCancelTitle;

  /// No description provided for @searchingCancelBody.
  ///
  /// In en, this message translates to:
  /// **'Donors will stop receiving updates and won\'t be able to respond.'**
  String get searchingCancelBody;

  /// No description provided for @searchingKeepRequest.
  ///
  /// In en, this message translates to:
  /// **'Keep request'**
  String get searchingKeepRequest;

  /// No description provided for @searchingCancelling.
  ///
  /// In en, this message translates to:
  /// **'Cancelling…'**
  String get searchingCancelling;

  /// No description provided for @searchingCreateSimilar.
  ///
  /// In en, this message translates to:
  /// **'Create similar request'**
  String get searchingCreateSimilar;

  /// No description provided for @searchingDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Request details'**
  String get searchingDetailsTitle;

  /// No description provided for @errorRequestNotFound.
  ///
  /// In en, this message translates to:
  /// **'This request could not be found.'**
  String get errorRequestNotFound;

  /// No description provided for @myRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'My requests'**
  String get myRequestsTitle;

  /// No description provided for @myRequestsFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get myRequestsFilterAll;

  /// No description provided for @myRequestsFilterOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get myRequestsFilterOpen;

  /// No description provided for @myRequestsFilterCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get myRequestsFilterCompleted;

  /// No description provided for @myRequestsFilterClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get myRequestsFilterClosed;

  /// No description provided for @myRequestsStatusOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get myRequestsStatusOpen;

  /// No description provided for @myRequestsStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get myRequestsStatusCompleted;

  /// No description provided for @myRequestsStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get myRequestsStatusCancelled;

  /// No description provided for @myRequestsStatusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get myRequestsStatusExpired;

  /// No description provided for @myRequestsAcceptedOfNeeded.
  ///
  /// In en, this message translates to:
  /// **'{accepted} accepted of {needed} needed'**
  String myRequestsAcceptedOfNeeded(int accepted, int needed);

  /// No description provided for @myRequestsCreatedOn.
  ///
  /// In en, this message translates to:
  /// **'Created {date}'**
  String myRequestsCreatedOn(String date);

  /// No description provided for @myRequestsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No blood requests yet'**
  String get myRequestsEmptyTitle;

  /// No description provided for @myRequestsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Requests you send will appear here so you can track donor responses.'**
  String get myRequestsEmptyBody;

  /// No description provided for @myRequestsEmptyFilteredTitle.
  ///
  /// In en, this message translates to:
  /// **'No requests in this filter'**
  String get myRequestsEmptyFilteredTitle;

  /// No description provided for @myRequestsEmptyFilteredBody.
  ///
  /// In en, this message translates to:
  /// **'Try switching filters or create a new blood request.'**
  String get myRequestsEmptyFilteredBody;

  /// No description provided for @myRequestsLoadFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your requests'**
  String get myRequestsLoadFailedTitle;

  /// No description provided for @myRequestsOfflineBanner.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Showing loaded requests.'**
  String get myRequestsOfflineBanner;

  /// No description provided for @myRequestsLoadMoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load more requests.'**
  String get myRequestsLoadMoreFailed;

  /// No description provided for @myRequestsRefreshFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t refresh requests.'**
  String get myRequestsRefreshFailed;

  /// No description provided for @requestDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Request details'**
  String get requestDetailTitle;

  /// No description provided for @requestDetailNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get requestDetailNoteLabel;

  /// No description provided for @requestDetailMapTitle.
  ///
  /// In en, this message translates to:
  /// **'Hospital location'**
  String get requestDetailMapTitle;

  /// No description provided for @requestDetailGetDirections.
  ///
  /// In en, this message translates to:
  /// **'Get directions'**
  String get requestDetailGetDirections;

  /// No description provided for @requestDetailDirectionsFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open maps on this device.'**
  String get requestDetailDirectionsFailed;

  /// No description provided for @requestDetailTimelineTitle.
  ///
  /// In en, this message translates to:
  /// **'Status timeline'**
  String get requestDetailTimelineTitle;

  /// No description provided for @requestDetailTimelineCreated.
  ///
  /// In en, this message translates to:
  /// **'Request created'**
  String get requestDetailTimelineCreated;

  /// No description provided for @requestDetailTimelineNotified.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Waiting to notify nearby donors} =1{1 donor notified} other{{count} donors notified}}'**
  String requestDetailTimelineNotified(int count);

  /// No description provided for @requestDetailTimelineAccepted.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Waiting for a donor to accept} =1{First donor accepted (1)} other{First donor accepted ({count})}}'**
  String requestDetailTimelineAccepted(int count);

  /// No description provided for @requestDetailTimelineDonated.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Donation at hospital} =1{1 donation confirmed} other{{count} donations confirmed}}'**
  String requestDetailTimelineDonated(int count);

  /// No description provided for @requestDetailTimelineCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get requestDetailTimelineCompleted;

  /// No description provided for @requestDetailTimelineCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get requestDetailTimelineCancelled;

  /// No description provided for @requestDetailTimelineExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get requestDetailTimelineExpired;

  /// No description provided for @requestDetailLiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Live search'**
  String get requestDetailLiveTitle;

  /// No description provided for @requestDetailOpenLiveSearch.
  ///
  /// In en, this message translates to:
  /// **'Open live search'**
  String get requestDetailOpenLiveSearch;

  /// No description provided for @requestDetailDonorsTitle.
  ///
  /// In en, this message translates to:
  /// **'Donors'**
  String get requestDetailDonorsTitle;

  /// No description provided for @requestDetailDonorNumber.
  ///
  /// In en, this message translates to:
  /// **'Donor {number}'**
  String requestDetailDonorNumber(int number);

  /// No description provided for @requestDetailDonorStatusAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get requestDetailDonorStatusAccepted;

  /// No description provided for @requestDetailDonorStatusDonated.
  ///
  /// In en, this message translates to:
  /// **'Donated'**
  String get requestDetailDonorStatusDonated;

  /// No description provided for @requestDetailDonorEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No donors have accepted yet'**
  String get requestDetailDonorEmptyTitle;

  /// No description provided for @requestDetailDonorEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'When a compatible donor accepts, they\'ll appear here anonymously.'**
  String get requestDetailDonorEmptyBody;

  /// No description provided for @requestDetailContactButton.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get requestDetailContactButton;

  /// No description provided for @requestDetailContactSoon.
  ///
  /// In en, this message translates to:
  /// **'Available in the next update'**
  String get requestDetailContactSoon;

  /// No description provided for @requestDetailAgoJustNow.
  ///
  /// In en, this message translates to:
  /// **'Accepted just now'**
  String get requestDetailAgoJustNow;

  /// No description provided for @requestDetailAgoMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =1{Accepted 1 min ago} other{Accepted {minutes} mins ago}}'**
  String requestDetailAgoMinutes(int minutes);

  /// No description provided for @requestDetailAgoHours.
  ///
  /// In en, this message translates to:
  /// **'{hours, plural, =1{Accepted 1 hr ago} other{Accepted {hours} hrs ago}}'**
  String requestDetailAgoHours(int hours);

  /// No description provided for @requestDetailAgoDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Accepted 1 day ago} other{Accepted {days} days ago}}'**
  String requestDetailAgoDays(int days);

  /// No description provided for @requestDetailMarkCompleted.
  ///
  /// In en, this message translates to:
  /// **'Mark as completed'**
  String get requestDetailMarkCompleted;

  /// No description provided for @requestDetailCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Mark request as completed?'**
  String get requestDetailCompleteTitle;

  /// No description provided for @requestDetailCompleteBody.
  ///
  /// In en, this message translates to:
  /// **'Confirm that you received the blood you needed. Notified donors will be informed that this request is now closed.'**
  String get requestDetailCompleteBody;

  /// No description provided for @requestDetailConfirmComplete.
  ///
  /// In en, this message translates to:
  /// **'Yes, completed'**
  String get requestDetailConfirmComplete;

  /// No description provided for @requestDetailCancelBody.
  ///
  /// In en, this message translates to:
  /// **'Notified and accepted donors will be informed that blood is no longer needed.'**
  String get requestDetailCancelBody;

  /// No description provided for @requestDetailCompleting.
  ///
  /// In en, this message translates to:
  /// **'Completing…'**
  String get requestDetailCompleting;

  /// No description provided for @requestDetailBackButton.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get requestDetailBackButton;

  /// No description provided for @requestDetailOfflineBanner.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Showing last loaded details.'**
  String get requestDetailOfflineBanner;

  /// No description provided for @requestDetailRefreshFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t refresh details.'**
  String get requestDetailRefreshFailed;

  /// No description provided for @errorMatchNotFound.
  ///
  /// In en, this message translates to:
  /// **'This request is no longer available.'**
  String get errorMatchNotFound;

  /// No description provided for @requestsTabMyRequests.
  ///
  /// In en, this message translates to:
  /// **'My requests'**
  String get requestsTabMyRequests;

  /// No description provided for @requestsTabForMe.
  ///
  /// In en, this message translates to:
  /// **'For me'**
  String get requestsTabForMe;

  /// No description provided for @incomingFilterPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get incomingFilterPending;

  /// No description provided for @incomingFilterAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get incomingFilterAccepted;

  /// No description provided for @incomingFilterPast.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get incomingFilterPast;

  /// No description provided for @incomingFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get incomingFilterAll;

  /// No description provided for @incomingListTitle.
  ///
  /// In en, this message translates to:
  /// **'Requests for me'**
  String get incomingListTitle;

  /// No description provided for @incomingPendingBadge.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 pending request} other{{count} pending requests}}'**
  String incomingPendingBadge(int count);

  /// No description provided for @incomingListEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No requests yet'**
  String get incomingListEmptyTitle;

  /// No description provided for @incomingListEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'When someone nearby needs a compatible blood group, their request will appear here.'**
  String get incomingListEmptyBody;

  /// No description provided for @incomingListFilteredEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No requests in this filter'**
  String get incomingListFilteredEmptyTitle;

  /// No description provided for @incomingListFilteredEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Try another filter to see more requests.'**
  String get incomingListFilteredEmptyBody;

  /// No description provided for @incomingListLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load incoming requests.'**
  String get incomingListLoadFailed;

  /// No description provided for @incomingListOffline.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Check your connection and try again.'**
  String get incomingListOffline;

  /// No description provided for @incomingListRefreshFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t refresh incoming requests.'**
  String get incomingListRefreshFailed;

  /// No description provided for @incomingListLoadMoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load more requests.'**
  String get incomingListLoadMoreFailed;

  /// No description provided for @incomingDistanceApprox.
  ///
  /// In en, this message translates to:
  /// **'About {distance} km away'**
  String incomingDistanceApprox(String distance);

  /// No description provided for @incomingTimeLeftMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =0{Less than a minute left} =1{1 minute left} other{{minutes} minutes left}}'**
  String incomingTimeLeftMinutes(int minutes);

  /// No description provided for @incomingTimeLeftHours.
  ///
  /// In en, this message translates to:
  /// **'{hours, plural, =1{1 hour left} other{{hours} hours left}}'**
  String incomingTimeLeftHours(int hours);

  /// No description provided for @incomingTimeLeftDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day left} other{{days} days left}}'**
  String incomingTimeLeftDays(int days);

  /// No description provided for @incomingUnits.
  ///
  /// In en, this message translates to:
  /// **'{units, plural, =1{1 unit needed} other{{units} units needed}}'**
  String incomingUnits(int units);

  /// No description provided for @incomingStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get incomingStatusPending;

  /// No description provided for @incomingStatusAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get incomingStatusAccepted;

  /// No description provided for @incomingStatusDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get incomingStatusDeclined;

  /// No description provided for @incomingStatusDonated.
  ///
  /// In en, this message translates to:
  /// **'Donated'**
  String get incomingStatusDonated;

  /// No description provided for @incomingExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get incomingExpired;

  /// No description provided for @incomingDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Someone nearby needs blood'**
  String get incomingDetailTitle;

  /// No description provided for @incomingDetailNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Request not found'**
  String get incomingDetailNotFoundTitle;

  /// No description provided for @incomingDetailNotFoundBody.
  ///
  /// In en, this message translates to:
  /// **'This request is no longer available to you.'**
  String get incomingDetailNotFoundBody;

  /// No description provided for @incomingDetailLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this request.'**
  String get incomingDetailLoadFailed;

  /// No description provided for @incomingDetailOffline.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Reconnect to load this request.'**
  String get incomingDetailOffline;

  /// No description provided for @incomingClosedBanner.
  ///
  /// In en, this message translates to:
  /// **'This request is closed.'**
  String get incomingClosedBanner;

  /// No description provided for @incomingAcceptButton.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get incomingAcceptButton;

  /// No description provided for @incomingDeclineButton.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get incomingDeclineButton;

  /// No description provided for @incomingAcceptConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Accept this request?'**
  String get incomingAcceptConfirmTitle;

  /// No description provided for @incomingAcceptConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'If you accept, your name and phone number will be shown to the person who asked for blood.'**
  String get incomingAcceptConfirmBody;

  /// No description provided for @incomingDeclineConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Decline this request?'**
  String get incomingDeclineConfirmTitle;

  /// No description provided for @incomingDeclineConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'You can no longer respond to this request after declining.'**
  String get incomingDeclineConfirmBody;

  /// No description provided for @incomingNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get incomingNotNow;

  /// No description provided for @incomingAcceptSuccess.
  ///
  /// In en, this message translates to:
  /// **'You accepted the request. Contact details are now available.'**
  String get incomingAcceptSuccess;

  /// No description provided for @incomingDeclineSuccess.
  ///
  /// In en, this message translates to:
  /// **'You declined the request.'**
  String get incomingDeclineSuccess;

  /// No description provided for @incomingRequestFull.
  ///
  /// In en, this message translates to:
  /// **'Enough donors have already accepted. Thank you!'**
  String get incomingRequestFull;

  /// No description provided for @incomingRequestClosed.
  ///
  /// In en, this message translates to:
  /// **'This request is closed.'**
  String get incomingRequestClosed;

  /// No description provided for @incomingContactCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Requester contact'**
  String get incomingContactCardTitle;

  /// No description provided for @incomingContactUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Contact is no longer available.'**
  String get incomingContactUnavailable;

  /// No description provided for @incomingContactLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading contact details…'**
  String get incomingContactLoading;

  /// No description provided for @incomingSafetyText.
  ///
  /// In en, this message translates to:
  /// **'Blood donation is voluntary. Never pay or ask for money. Meet at the hospital and confirm with the hospital staff.'**
  String get incomingSafetyText;

  /// No description provided for @incomingReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get incomingReport;

  /// No description provided for @incomingReportComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Reporting will be available in a future update.'**
  String get incomingReportComingSoon;

  /// No description provided for @incomingWithdrawButton.
  ///
  /// In en, this message translates to:
  /// **'I can\'t donate anymore'**
  String get incomingWithdrawButton;

  /// No description provided for @incomingWithdrawTitle.
  ///
  /// In en, this message translates to:
  /// **'Withdraw your acceptance?'**
  String get incomingWithdrawTitle;

  /// No description provided for @incomingWithdrawBody.
  ///
  /// In en, this message translates to:
  /// **'The requester will be notified that you can no longer donate.'**
  String get incomingWithdrawBody;

  /// No description provided for @incomingWithdrawSuccess.
  ///
  /// In en, this message translates to:
  /// **'Your acceptance was withdrawn.'**
  String get incomingWithdrawSuccess;

  /// No description provided for @contactCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get contactCall;

  /// No description provided for @contactSms.
  ///
  /// In en, this message translates to:
  /// **'SMS'**
  String get contactSms;

  /// No description provided for @contactCopyNumber.
  ///
  /// In en, this message translates to:
  /// **'Copy number'**
  String get contactCopyNumber;

  /// No description provided for @contactNumberCopied.
  ///
  /// In en, this message translates to:
  /// **'Number copied.'**
  String get contactNumberCopied;

  /// No description provided for @contactActionUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This action isn\'t available on your device. You can still copy the number.'**
  String get contactActionUnavailable;

  /// No description provided for @contactDirections.
  ///
  /// In en, this message translates to:
  /// **'Directions to hospital'**
  String get contactDirections;

  /// No description provided for @contactDirectionsFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open directions.'**
  String get contactDirectionsFailed;

  /// No description provided for @requesterContactSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Donor contact'**
  String get requesterContactSheetTitle;

  /// No description provided for @requesterContactSafetyText.
  ///
  /// In en, this message translates to:
  /// **'Please confirm with the donor and the hospital.'**
  String get requesterContactSafetyText;

  /// No description provided for @requesterContactUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Contact is no longer available.'**
  String get requesterContactUnavailable;

  /// No description provided for @requesterContactLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading contact details…'**
  String get requesterContactLoading;

  /// No description provided for @donorLastDonationHelper.
  ///
  /// In en, this message translates to:
  /// **'This updates automatically when a requester confirms your donation. You can also set it for donations outside the app.'**
  String get donorLastDonationHelper;

  /// No description provided for @requestDetailMarkDonated.
  ///
  /// In en, this message translates to:
  /// **'Mark as donated'**
  String get requestDetailMarkDonated;

  /// No description provided for @requestDetailMarkingDonated.
  ///
  /// In en, this message translates to:
  /// **'Marking as donated…'**
  String get requestDetailMarkingDonated;

  /// No description provided for @markDonationDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Mark this donation as completed?'**
  String get markDonationDialogTitle;

  /// No description provided for @markDonationDialogBody.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Confirm that this donor has donated blood. This cannot be undone. The donor\'s last donation date will update, and they won\'t be eligible to donate again for 1 day.} other{Confirm that this donor has donated blood. This cannot be undone. The donor\'s last donation date will update, and they won\'t be eligible to donate again for {days} days.}}'**
  String markDonationDialogBody(int days);

  /// No description provided for @markDonationConfirm.
  ///
  /// In en, this message translates to:
  /// **'Yes, mark as donated'**
  String get markDonationConfirm;

  /// No description provided for @markDonationCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get markDonationCancel;

  /// No description provided for @markDonationSuccess.
  ///
  /// In en, this message translates to:
  /// **'Donation confirmed. Thank you for updating the request.'**
  String get markDonationSuccess;

  /// No description provided for @markDonationGapLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the donation rest period. Please try again.'**
  String get markDonationGapLoadFailed;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTitle;

  /// No description provided for @historyOverviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Donation summary'**
  String get historyOverviewTitle;

  /// No description provided for @historyTotalDonationsLabel.
  ///
  /// In en, this message translates to:
  /// **'Total donations'**
  String get historyTotalDonationsLabel;

  /// No description provided for @historyDonationsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No donations yet} =1{1 donation} other{{count} donations}}'**
  String historyDonationsCount(int count);

  /// No description provided for @historyNextEligibleDate.
  ///
  /// In en, this message translates to:
  /// **'Next eligible to donate: {date}'**
  String historyNextEligibleDate(String date);

  /// No description provided for @historyOverviewRefreshFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t refresh your donation summary.'**
  String get historyOverviewRefreshFailed;

  /// No description provided for @historySummaryOfflineBanner.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Showing your last loaded donation summary.'**
  String get historySummaryOfflineBanner;

  /// No description provided for @historySummaryLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your donation summary.'**
  String get historySummaryLoadFailed;

  /// No description provided for @historySummaryOffline.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Reconnect to load your donation summary.'**
  String get historySummaryOffline;

  /// No description provided for @historyBecomeDonorTitle.
  ///
  /// In en, this message translates to:
  /// **'Start your donation journey'**
  String get historyBecomeDonorTitle;

  /// No description provided for @historyBecomeDonorBody.
  ///
  /// In en, this message translates to:
  /// **'Register as a donor to track donations and help people nearby.'**
  String get historyBecomeDonorBody;

  /// No description provided for @historyBecomeDonorAction.
  ///
  /// In en, this message translates to:
  /// **'Become a donor'**
  String get historyBecomeDonorAction;

  /// No description provided for @historyDonorEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No donations recorded yet'**
  String get historyDonorEmptyTitle;

  /// No description provided for @historyDonorEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'After a requester confirms your donation, it will appear here so you can keep track.'**
  String get historyDonorEmptyBody;

  /// No description provided for @historyMyDonationsTab.
  ///
  /// In en, this message translates to:
  /// **'My donations'**
  String get historyMyDonationsTab;

  /// No description provided for @historyMyRequestsTab.
  ///
  /// In en, this message translates to:
  /// **'My requests'**
  String get historyMyRequestsTab;

  /// No description provided for @historyViewAllDonations.
  ///
  /// In en, this message translates to:
  /// **'View all donations'**
  String get historyViewAllDonations;

  /// No description provided for @historyDonationsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your donation history.'**
  String get historyDonationsLoadFailed;

  /// No description provided for @historyDonationsOffline.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Reconnect to load your donation history.'**
  String get historyDonationsOffline;

  /// No description provided for @historyDonationsOfflineBanner.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Showing your last loaded donations.'**
  String get historyDonationsOfflineBanner;

  /// No description provided for @historyDonationsRefreshFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t refresh your donations.'**
  String get historyDonationsRefreshFailed;

  /// No description provided for @historyLoadMoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load more donations.'**
  String get historyLoadMoreFailed;

  /// No description provided for @historyLoadMoreRequests.
  ///
  /// In en, this message translates to:
  /// **'Load more requests'**
  String get historyLoadMoreRequests;

  /// No description provided for @historyPendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Waiting for confirmation'**
  String get historyPendingTitle;

  /// No description provided for @historyPendingEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing waiting for confirmation'**
  String get historyPendingEmptyTitle;

  /// No description provided for @historyPendingEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Accepted requests appear here until the requester confirms your donation.'**
  String get historyPendingEmptyBody;

  /// No description provided for @historyPendingBody.
  ///
  /// In en, this message translates to:
  /// **'Accepted. Contact the requester to coordinate your donation.'**
  String get historyPendingBody;

  /// No description provided for @historyPendingNeededBy.
  ///
  /// In en, this message translates to:
  /// **'Needed by {date}'**
  String historyPendingNeededBy(String date);

  /// No description provided for @historyPendingLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load waiting confirmations.'**
  String get historyPendingLoadFailed;

  /// No description provided for @historyPendingOffline.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Reconnect to see waiting confirmations.'**
  String get historyPendingOffline;

  /// No description provided for @historyPendingOfflineBanner.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Showing your last loaded confirmations.'**
  String get historyPendingOfflineBanner;

  /// No description provided for @historyPendingRefreshFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t refresh waiting confirmations.'**
  String get historyPendingRefreshFailed;

  /// No description provided for @historyDonatedOn.
  ///
  /// In en, this message translates to:
  /// **'Donated on {date}'**
  String historyDonatedOn(String date);

  /// No description provided for @historyRequestEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No completed or closed requests yet'**
  String get historyRequestEmptyTitle;

  /// No description provided for @historyRequestEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Requests you complete or close will appear here for reference.'**
  String get historyRequestEmptyBody;

  /// No description provided for @historyRequestCreateSimilar.
  ///
  /// In en, this message translates to:
  /// **'Create similar request'**
  String get historyRequestCreateSimilar;

  /// No description provided for @historyRequestsOffline.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Reconnect to see completed and closed requests.'**
  String get historyRequestsOffline;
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
      <String>['en', 'ne'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ne':
      return AppLocalizationsNe();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
