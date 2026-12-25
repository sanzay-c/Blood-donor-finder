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

  /// No description provided for @authPasswordLoginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in using the email and password you set up.'**
  String get authPasswordLoginSubtitle;

  /// No description provided for @authSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authSignIn;

  /// No description provided for @authSignUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get authSignUpTitle;

  /// No description provided for @authSignUpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your email, then add your name, phone number, and password.'**
  String get authSignUpSubtitle;

  /// No description provided for @authCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'New here? Create an account'**
  String get authCreateAccount;

  /// No description provided for @authAlreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get authAlreadyHaveAccount;

  /// No description provided for @authPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPasswordLabel;

  /// No description provided for @authPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get authPasswordHint;

  /// No description provided for @authConfirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get authConfirmPasswordLabel;

  /// No description provided for @authConfirmPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the password again'**
  String get authConfirmPasswordHint;

  /// No description provided for @authForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot or need to set your password?'**
  String get authForgotPassword;

  /// No description provided for @authSetPassword.
  ///
  /// In en, this message translates to:
  /// **'Set password'**
  String get authSetPassword;

  /// No description provided for @authPasswordUpdated.
  ///
  /// In en, this message translates to:
  /// **'Your password has been updated.'**
  String get authPasswordUpdated;

  /// No description provided for @authResetEmailSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your account email. We\'ll send a code to verify it and let you set a password.'**
  String get authResetEmailSubtitle;

  /// No description provided for @authResetCodeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code sent to your email.'**
  String get authResetCodeSubtitle;

  /// No description provided for @authResetPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a new password for your account.'**
  String get authResetPasswordSubtitle;

  /// No description provided for @authPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a password.'**
  String get authPasswordRequired;

  /// No description provided for @authPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters.'**
  String get authPasswordTooShort;

  /// No description provided for @authPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get authPasswordMismatch;

  /// No description provided for @authInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Email or password is incorrect.'**
  String get authInvalidCredentials;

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

  /// No description provided for @errorNameInvalid.
  ///
  /// In en, this message translates to:
  /// **'Name must be between 2 and 60 characters.'**
  String get errorNameInvalid;

  /// No description provided for @errorDeleteAccountFailed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t delete your account. Please try again.'**
  String get errorDeleteAccountFailed;

  /// No description provided for @errorLinkOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open that link. Please try again.'**
  String get errorLinkOpenFailed;

  /// No description provided for @profileEditAccount.
  ///
  /// In en, this message translates to:
  /// **'Edit account'**
  String get profileEditAccount;

  /// No description provided for @profileSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Account, language, appearance and privacy'**
  String get profileSettingsSubtitle;

  /// No description provided for @profileAccountUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Account details aren\'t available right now.'**
  String get profileAccountUnavailable;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsSectionPreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get settingsSectionPreferences;

  /// No description provided for @settingsSectionPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy and data'**
  String get settingsSectionPrivacy;

  /// No description provided for @settingsSectionAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsSectionAbout;

  /// No description provided for @settingsEditAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Name, phone and email'**
  String get settingsEditAccountSubtitle;

  /// No description provided for @settingsNotificationsHint.
  ///
  /// In en, this message translates to:
  /// **'These switches control push alerts on this device. Manage notification permission in device settings.'**
  String get settingsNotificationsHint;

  /// No description provided for @settingsDataUseSubtitle.
  ///
  /// In en, this message translates to:
  /// **'What we collect and who can see it'**
  String get settingsDataUseSubtitle;

  /// No description provided for @settingsVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settingsVersionLabel;

  /// No description provided for @settingsVersionValue.
  ///
  /// In en, this message translates to:
  /// **'{version} ({build})'**
  String settingsVersionValue(String version, String build);

  /// No description provided for @settingsDevFlavor.
  ///
  /// In en, this message translates to:
  /// **'Developer build · {flavor}'**
  String settingsDevFlavor(String flavor);

  /// No description provided for @settingsLicensesLabel.
  ///
  /// In en, this message translates to:
  /// **'Open source licenses'**
  String get settingsLicensesLabel;

  /// No description provided for @settingsSupportLabel.
  ///
  /// In en, this message translates to:
  /// **'Contact support'**
  String get settingsSupportLabel;

  /// No description provided for @settingsSupportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Questions, feedback, or privacy requests'**
  String get settingsSupportSubtitle;

  /// No description provided for @settingsLogoutSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out of this device'**
  String get settingsLogoutSubtitle;

  /// No description provided for @settingsDangerZone.
  ///
  /// In en, this message translates to:
  /// **'Danger zone'**
  String get settingsDangerZone;

  /// No description provided for @settingsDeleteAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Permanently remove your account and data'**
  String get settingsDeleteAccountSubtitle;

  /// No description provided for @settingsChooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose language'**
  String get settingsChooseLanguage;

  /// No description provided for @settingsChooseTheme.
  ///
  /// In en, this message translates to:
  /// **'Choose appearance'**
  String get settingsChooseTheme;

  /// No description provided for @settingsLanguageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Used across the app'**
  String get settingsLanguageSubtitle;

  /// No description provided for @settingsNotificationPermissionLabel.
  ///
  /// In en, this message translates to:
  /// **'System notification permission'**
  String get settingsNotificationPermissionLabel;

  /// No description provided for @settingsPermissionGranted.
  ///
  /// In en, this message translates to:
  /// **'Allowed'**
  String get settingsPermissionGranted;

  /// No description provided for @settingsPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Not allowed'**
  String get settingsPermissionDenied;

  /// No description provided for @settingsPermissionBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked in device settings'**
  String get settingsPermissionBlocked;

  /// No description provided for @settingsPermissionUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get settingsPermissionUnavailable;

  /// No description provided for @settingsPermissionLoading.
  ///
  /// In en, this message translates to:
  /// **'Checking permission…'**
  String get settingsPermissionLoading;

  /// No description provided for @settingsPermissionAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications'**
  String get settingsPermissionAllow;

  /// No description provided for @settingsPermissionRequesting.
  ///
  /// In en, this message translates to:
  /// **'Requesting…'**
  String get settingsPermissionRequesting;

  /// No description provided for @settingsOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get settingsOpenSettings;

  /// No description provided for @settingsNotificationPermissionNeededTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications'**
  String get settingsNotificationPermissionNeededTitle;

  /// No description provided for @settingsNotificationPermissionNeededBody.
  ///
  /// In en, this message translates to:
  /// **'To receive push alerts, allow notifications for Blood Donor Finder in device settings.'**
  String get settingsNotificationPermissionNeededBody;

  /// No description provided for @settingsNotificationPermissionRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get settingsNotificationPermissionRetry;

  /// No description provided for @settingsPushRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Requests near me'**
  String get settingsPushRequestsTitle;

  /// No description provided for @settingsPushRequestsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Alerts about blood requests I can help with'**
  String get settingsPushRequestsSubtitle;

  /// No description provided for @settingsPushUpdatesTitle.
  ///
  /// In en, this message translates to:
  /// **'Updates about my requests and donations'**
  String get settingsPushUpdatesTitle;

  /// No description provided for @settingsPushUpdatesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Responses, confirmations, and status changes'**
  String get settingsPushUpdatesSubtitle;

  /// No description provided for @settingsBlockedBody.
  ///
  /// In en, this message translates to:
  /// **'Manage people you have blocked.'**
  String get settingsBlockedBody;

  /// No description provided for @settingsDataUseTitle.
  ///
  /// In en, this message translates to:
  /// **'How your data is used'**
  String get settingsDataUseTitle;

  /// No description provided for @dataUseTitle.
  ///
  /// In en, this message translates to:
  /// **'How your data is used'**
  String get dataUseTitle;

  /// No description provided for @dataUseIntro.
  ///
  /// In en, this message translates to:
  /// **'Blood Donor Finder shares only what is needed to match donors safely.'**
  String get dataUseIntro;

  /// No description provided for @dataUseAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Account information'**
  String get dataUseAccountTitle;

  /// No description provided for @dataUseAccountBody.
  ///
  /// In en, this message translates to:
  /// **'Your email is used to sign in. Your name and phone number help requesters coordinate a donation with you.'**
  String get dataUseAccountBody;

  /// No description provided for @dataUseDonorTitle.
  ///
  /// In en, this message translates to:
  /// **'Donor profile'**
  String get dataUseDonorTitle;

  /// No description provided for @dataUseDonorBody.
  ///
  /// In en, this message translates to:
  /// **'Your blood group, district, approximate area, and availability are shown to people looking for compatible donors. Your phone number and exact location are not shown until you accept a request.'**
  String get dataUseDonorBody;

  /// No description provided for @dataUseRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Requests and donations'**
  String get dataUseRequestsTitle;

  /// No description provided for @dataUseRequestsBody.
  ///
  /// In en, this message translates to:
  /// **'We store requests, responses, and donation confirmations so you and the requester can track them.'**
  String get dataUseRequestsBody;

  /// No description provided for @dataUseNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get dataUseNotificationsTitle;

  /// No description provided for @dataUseNotificationsBody.
  ///
  /// In en, this message translates to:
  /// **'Device tokens are used to send alerts. You can turn off push alerts in Settings or delete your account to remove your data.'**
  String get dataUseNotificationsBody;

  /// No description provided for @dataUseStorageTitle.
  ///
  /// In en, this message translates to:
  /// **'On this device'**
  String get dataUseStorageTitle;

  /// No description provided for @dataUseStorageBody.
  ///
  /// In en, this message translates to:
  /// **'Recent hospital names, shown thank-you IDs, and request drafts are stored only on this device. Signing out or deleting your account clears them while keeping your language and theme.'**
  String get dataUseStorageBody;

  /// No description provided for @dataUseContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Questions or privacy requests'**
  String get dataUseContactTitle;

  /// No description provided for @dataUseContactBody.
  ///
  /// In en, this message translates to:
  /// **'Contact support for privacy questions or help with your data.'**
  String get dataUseContactBody;

  /// No description provided for @dataUseContactAction.
  ///
  /// In en, this message translates to:
  /// **'Contact support'**
  String get dataUseContactAction;

  /// No description provided for @editAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit account'**
  String get editAccountTitle;

  /// No description provided for @editAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Update the name and phone number linked to your account.'**
  String get editAccountSubtitle;

  /// No description provided for @editAccountEmailReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Email cannot be changed in this version'**
  String get editAccountEmailReadOnly;

  /// No description provided for @editAccountNameHelper.
  ///
  /// In en, this message translates to:
  /// **'2–60 characters'**
  String get editAccountNameHelper;

  /// No description provided for @editAccountSaveName.
  ///
  /// In en, this message translates to:
  /// **'Save name'**
  String get editAccountSaveName;

  /// No description provided for @editAccountSavePhone.
  ///
  /// In en, this message translates to:
  /// **'Save phone'**
  String get editAccountSavePhone;

  /// No description provided for @editAccountNameSaved.
  ///
  /// In en, this message translates to:
  /// **'Name updated'**
  String get editAccountNameSaved;

  /// No description provided for @editAccountPhoneSaved.
  ///
  /// In en, this message translates to:
  /// **'Phone updated'**
  String get editAccountPhoneSaved;

  /// No description provided for @logoutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get logoutConfirmTitle;

  /// No description provided for @logoutConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'You will need to verify your email again to sign in on this device.'**
  String get logoutConfirmBody;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your account'**
  String get deleteAccountIntroTitle;

  /// No description provided for @deleteAccountIntroBody.
  ///
  /// In en, this message translates to:
  /// **'Deleting your account cannot be undone. Your donor information and account access will be removed.'**
  String get deleteAccountIntroBody;

  /// No description provided for @deleteAccountBulletAccount.
  ///
  /// In en, this message translates to:
  /// **'Your account, profile, and donor details'**
  String get deleteAccountBulletAccount;

  /// No description provided for @deleteAccountBulletRequests.
  ///
  /// In en, this message translates to:
  /// **'Your blood requests and donation records'**
  String get deleteAccountBulletRequests;

  /// No description provided for @deleteAccountBulletDevices.
  ///
  /// In en, this message translates to:
  /// **'Your notification devices and sign-in access'**
  String get deleteAccountBulletDevices;

  /// No description provided for @deleteAccountBulletLocal.
  ///
  /// In en, this message translates to:
  /// **'Recent hospitals, thank-you IDs, and request drafts saved on this device'**
  String get deleteAccountBulletLocal;

  /// No description provided for @deleteAccountEmailInstruction.
  ///
  /// In en, this message translates to:
  /// **'Type your email address to confirm'**
  String get deleteAccountEmailInstruction;

  /// No description provided for @deleteAccountEmailMismatch.
  ///
  /// In en, this message translates to:
  /// **'Enter the email address for this account to continue.'**
  String get deleteAccountEmailMismatch;

  /// No description provided for @deleteAccountConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get deleteAccountConfirmButton;

  /// No description provided for @deleteAccountConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account permanently?'**
  String get deleteAccountConfirmTitle;

  /// No description provided for @deleteAccountConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone. Your account will be deleted immediately.'**
  String get deleteAccountConfirmBody;

  /// No description provided for @deleteAccountDeleting.
  ///
  /// In en, this message translates to:
  /// **'Deleting your account…'**
  String get deleteAccountDeleting;

  /// No description provided for @deleteAccountErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t delete your account'**
  String get deleteAccountErrorTitle;

  /// No description provided for @deleteAccountAccountUnavailable.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load your account details. Please try again.'**
  String get deleteAccountAccountUnavailable;

  /// No description provided for @accountDeletedLoginNotice.
  ///
  /// In en, this message translates to:
  /// **'Your account was deleted'**
  String get accountDeletedLoginNotice;

  /// No description provided for @settingsBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Blocked users'**
  String get settingsBlockedTitle;

  /// No description provided for @deleteAccountKeptLocal.
  ///
  /// In en, this message translates to:
  /// **'Your language and appearance preferences stay on this device.'**
  String get deleteAccountKeptLocal;

  /// No description provided for @safetyReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Report or block'**
  String get safetyReportTitle;

  /// No description provided for @safetyReportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tell us what happened. Your report is private.'**
  String get safetyReportSubtitle;

  /// No description provided for @safetyReportReasonHeading.
  ///
  /// In en, this message translates to:
  /// **'What happened?'**
  String get safetyReportReasonHeading;

  /// No description provided for @safetyReportSafetyNote.
  ///
  /// In en, this message translates to:
  /// **'Blood donation is voluntary. Never pay or ask for money.'**
  String get safetyReportSafetyNote;

  /// No description provided for @safetyReportUnsafeNote.
  ///
  /// In en, this message translates to:
  /// **'If you feel unsafe, leave the situation and contact the local authorities.'**
  String get safetyReportUnsafeNote;

  /// No description provided for @safetyReportDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Add details (optional)'**
  String get safetyReportDetailsTitle;

  /// No description provided for @safetyReportDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'Anything that helps us understand what happened.'**
  String get safetyReportDetailsHint;

  /// No description provided for @safetyReportDetailsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Don\'t include personal or medical information.'**
  String get safetyReportDetailsPrivacy;

  /// No description provided for @safetyReportDetailsTooLong.
  ///
  /// In en, this message translates to:
  /// **'Keep details under 500 characters.'**
  String get safetyReportDetailsTooLong;

  /// No description provided for @safetyReportReasonRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a reason to continue.'**
  String get safetyReportReasonRequired;

  /// No description provided for @safetyAlsoBlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Also block this user'**
  String get safetyAlsoBlockTitle;

  /// No description provided for @safetyAlsoBlockSubtitle.
  ///
  /// In en, this message translates to:
  /// **'They won\'t be able to contact you or see your requests, and any open match between you will close.'**
  String get safetyAlsoBlockSubtitle;

  /// No description provided for @safetyReportSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit report'**
  String get safetyReportSubmit;

  /// No description provided for @safetyReportSubmitting.
  ///
  /// In en, this message translates to:
  /// **'Submitting…'**
  String get safetyReportSubmitting;

  /// No description provided for @safetyReportDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this report?'**
  String get safetyReportDiscardTitle;

  /// No description provided for @safetyReportDiscardBody.
  ///
  /// In en, this message translates to:
  /// **'Your reason and details won\'t be sent.'**
  String get safetyReportDiscardBody;

  /// No description provided for @safetyReportDiscardConfirm.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get safetyReportDiscardConfirm;

  /// No description provided for @safetyReportSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Report submitted'**
  String get safetyReportSuccessTitle;

  /// No description provided for @safetyReportSuccessBody.
  ///
  /// In en, this message translates to:
  /// **'Thanks for helping keep the community safe. We\'ll review your report.'**
  String get safetyReportSuccessBody;

  /// No description provided for @safetyReportSuccessBlockedBody.
  ///
  /// In en, this message translates to:
  /// **'Thanks for helping keep the community safe. This user has also been blocked.'**
  String get safetyReportSuccessBlockedBody;

  /// No description provided for @safetyReportDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get safetyReportDone;

  /// No description provided for @safetyMenuTooltip.
  ///
  /// In en, this message translates to:
  /// **'Safety options'**
  String get safetyMenuTooltip;

  /// No description provided for @safetyReportAction.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get safetyReportAction;

  /// No description provided for @safetyBlockAction.
  ///
  /// In en, this message translates to:
  /// **'Block user'**
  String get safetyBlockAction;

  /// No description provided for @safetyBlockConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Block this user?'**
  String get safetyBlockConfirmTitle;

  /// No description provided for @safetyBlockConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'They won\'t be able to contact you or see your requests. Any open match between you will close. This won\'t notify them.'**
  String get safetyBlockConfirmBody;

  /// No description provided for @safetyBlockConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get safetyBlockConfirmAction;

  /// No description provided for @safetyBlocking.
  ///
  /// In en, this message translates to:
  /// **'Blocking…'**
  String get safetyBlocking;

  /// No description provided for @safetyBlockedMessage.
  ///
  /// In en, this message translates to:
  /// **'User blocked.'**
  String get safetyBlockedMessage;

  /// No description provided for @reportReasonFakeRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Fake or prank request'**
  String get reportReasonFakeRequestTitle;

  /// No description provided for @reportReasonFakeRequestBody.
  ///
  /// In en, this message translates to:
  /// **'The request or donation details seem false or made up.'**
  String get reportReasonFakeRequestBody;

  /// No description provided for @reportReasonAskingForMoneyTitle.
  ///
  /// In en, this message translates to:
  /// **'Asking for money'**
  String get reportReasonAskingForMoneyTitle;

  /// No description provided for @reportReasonAskingForMoneyBody.
  ///
  /// In en, this message translates to:
  /// **'They asked for payment, a bribe, or money for blood.'**
  String get reportReasonAskingForMoneyBody;

  /// No description provided for @reportReasonHarassmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Harassment or threats'**
  String get reportReasonHarassmentTitle;

  /// No description provided for @reportReasonHarassmentBody.
  ///
  /// In en, this message translates to:
  /// **'They sent abusive messages, threats, or unwanted contact.'**
  String get reportReasonHarassmentBody;

  /// No description provided for @reportReasonWrongInformationTitle.
  ///
  /// In en, this message translates to:
  /// **'Wrong or misleading information'**
  String get reportReasonWrongInformationTitle;

  /// No description provided for @reportReasonWrongInformationBody.
  ///
  /// In en, this message translates to:
  /// **'They gave a false hospital, time, blood need, or identity.'**
  String get reportReasonWrongInformationBody;

  /// No description provided for @reportReasonNoShowTitle.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t show up'**
  String get reportReasonNoShowTitle;

  /// No description provided for @reportReasonNoShowBody.
  ///
  /// In en, this message translates to:
  /// **'They confirmed the donation but didn\'t come to the hospital.'**
  String get reportReasonNoShowBody;

  /// No description provided for @reportReasonSpamTitle.
  ///
  /// In en, this message translates to:
  /// **'Spam or repeated messages'**
  String get reportReasonSpamTitle;

  /// No description provided for @reportReasonSpamBody.
  ///
  /// In en, this message translates to:
  /// **'They sent unwanted promotions or repeated messages.'**
  String get reportReasonSpamBody;

  /// No description provided for @reportReasonOtherTitle.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get reportReasonOtherTitle;

  /// No description provided for @reportReasonOtherBody.
  ///
  /// In en, this message translates to:
  /// **'Another safety or trust problem not listed here.'**
  String get reportReasonOtherBody;

  /// No description provided for @safetyErrorInvalidReason.
  ///
  /// In en, this message translates to:
  /// **'Choose a valid reason and try again.'**
  String get safetyErrorInvalidReason;

  /// No description provided for @safetyErrorDetailsTooLong.
  ///
  /// In en, this message translates to:
  /// **'Details must be 500 characters or fewer.'**
  String get safetyErrorDetailsTooLong;

  /// No description provided for @safetyErrorAlreadyReported.
  ///
  /// In en, this message translates to:
  /// **'You have already reported this match.'**
  String get safetyErrorAlreadyReported;

  /// No description provided for @safetyErrorRateLimited.
  ///
  /// In en, this message translates to:
  /// **'You\'ve reached the report limit. Please try again later.'**
  String get safetyErrorRateLimited;

  /// No description provided for @safetyErrorNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'You can\'t report or block this user right now.'**
  String get safetyErrorNotAllowed;

  /// No description provided for @blockedUsersLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading blocked users…'**
  String get blockedUsersLoading;

  /// No description provided for @blockedUsersEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No blocked users'**
  String get blockedUsersEmptyTitle;

  /// No description provided for @blockedUsersEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'People you block will appear here.'**
  String get blockedUsersEmptyBody;

  /// No description provided for @blockedUsersOffline.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Reconnect to load blocked users.'**
  String get blockedUsersOffline;

  /// No description provided for @blockedUsersErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load blocked users'**
  String get blockedUsersErrorTitle;

  /// No description provided for @blockedUsersErrorBody.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get blockedUsersErrorBody;

  /// No description provided for @blockedUsersUnknownName.
  ///
  /// In en, this message translates to:
  /// **'Unknown user'**
  String get blockedUsersUnknownName;

  /// Date a user was blocked
  ///
  /// In en, this message translates to:
  /// **'Blocked on {date}'**
  String blockedUsersBlockedOn(String date);

  /// No description provided for @blockedUsersUnblockAction.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get blockedUsersUnblockAction;

  /// No description provided for @blockedUsersUnblockConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Unblock this user?'**
  String get blockedUsersUnblockConfirmTitle;

  /// No description provided for @blockedUsersUnblockConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'They will be able to see your requests and contact you again if you match. You can block them again later.'**
  String get blockedUsersUnblockConfirmBody;

  /// No description provided for @blockedUsersUnblockConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get blockedUsersUnblockConfirmAction;

  /// No description provided for @blockedUsersUnblocking.
  ///
  /// In en, this message translates to:
  /// **'Unblocking…'**
  String get blockedUsersUnblocking;

  /// No description provided for @blockedUsersUnblockedMessage.
  ///
  /// In en, this message translates to:
  /// **'User unblocked.'**
  String get blockedUsersUnblockedMessage;

  /// No description provided for @accountSuspendedTitle.
  ///
  /// In en, this message translates to:
  /// **'Account suspended'**
  String get accountSuspendedTitle;

  /// No description provided for @accountSuspendedBody.
  ///
  /// In en, this message translates to:
  /// **'Your Blood Donor Finder account has been suspended. You can\'t use the app or contact donors and requesters right now.'**
  String get accountSuspendedBody;

  /// No description provided for @accountSuspendedSupportNote.
  ///
  /// In en, this message translates to:
  /// **'If you think this is a mistake, contact support. Never pay anyone for blood or donations.'**
  String get accountSuspendedSupportNote;

  /// No description provided for @accountSuspendedContactSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact support'**
  String get accountSuspendedContactSupport;

  /// No description provided for @accountSuspendedDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get accountSuspendedDeleteAccount;

  /// No description provided for @adminAppTitle.
  ///
  /// In en, this message translates to:
  /// **'Blood Donor Finder — Admin'**
  String get adminAppTitle;

  /// No description provided for @adminBrandSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Nepal Community Trust & Safety'**
  String get adminBrandSubtitle;

  /// No description provided for @adminCheckingSession.
  ///
  /// In en, this message translates to:
  /// **'Checking admin access…'**
  String get adminCheckingSession;

  /// No description provided for @adminSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Admin sign in'**
  String get adminSignInTitle;

  /// No description provided for @adminSignInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your admin email and we\'ll send you a 6-digit code.'**
  String get adminSignInSubtitle;

  /// No description provided for @adminOtpTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get adminOtpTitle;

  /// No description provided for @adminOtpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code we sent to your admin email.'**
  String get adminOtpSubtitle;

  /// No description provided for @adminMfaSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up two-factor authentication'**
  String get adminMfaSetupTitle;

  /// No description provided for @adminMfaSetupBody.
  ///
  /// In en, this message translates to:
  /// **'Scan this QR code with an authenticator app, then enter the 6-digit code it shows.'**
  String get adminMfaSetupBody;

  /// No description provided for @adminMfaQrLabel.
  ///
  /// In en, this message translates to:
  /// **'Authenticator QR code'**
  String get adminMfaQrLabel;

  /// No description provided for @adminMfaSecretLabel.
  ///
  /// In en, this message translates to:
  /// **'Can\'t scan? Enter this setup key manually:'**
  String get adminMfaSecretLabel;

  /// No description provided for @adminMfaSettingUp.
  ///
  /// In en, this message translates to:
  /// **'Preparing your authenticator setup…'**
  String get adminMfaSettingUp;

  /// No description provided for @adminMfaSetupRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry setup'**
  String get adminMfaSetupRetry;

  /// No description provided for @adminMfaChallengeTitle.
  ///
  /// In en, this message translates to:
  /// **'Two-factor verification'**
  String get adminMfaChallengeTitle;

  /// No description provided for @adminMfaChallengeBody.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code from your authenticator app.'**
  String get adminMfaChallengeBody;

  /// No description provided for @adminMfaCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Authenticator code'**
  String get adminMfaCodeLabel;

  /// No description provided for @adminMfaVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify and continue'**
  String get adminMfaVerify;

  /// No description provided for @adminSignedOutInactivity.
  ///
  /// In en, this message translates to:
  /// **'You were signed out after 30 minutes of inactivity.'**
  String get adminSignedOutInactivity;

  /// No description provided for @adminNotAuthorized.
  ///
  /// In en, this message translates to:
  /// **'This account doesn\'t have admin access.'**
  String get adminNotAuthorized;

  /// No description provided for @adminSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get adminSignOut;

  /// No description provided for @adminSignOutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out of admin?'**
  String get adminSignOutConfirmTitle;

  /// No description provided for @adminSignOutConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ll need to verify your email and authenticator again.'**
  String get adminSignOutConfirmBody;

  /// No description provided for @adminNavDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get adminNavDashboard;

  /// No description provided for @adminNavDonors.
  ///
  /// In en, this message translates to:
  /// **'Donors'**
  String get adminNavDonors;

  /// No description provided for @adminNavReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get adminNavReports;

  /// No description provided for @adminNavAudit.
  ///
  /// In en, this message translates to:
  /// **'Audit log'**
  String get adminNavAudit;

  /// No description provided for @adminMenuTooltip.
  ///
  /// In en, this message translates to:
  /// **'Open navigation'**
  String get adminMenuTooltip;

  /// No description provided for @adminRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get adminRefresh;

  /// No description provided for @adminErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this page'**
  String get adminErrorTitle;

  /// No description provided for @adminOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline'**
  String get adminOfflineTitle;

  /// No description provided for @adminOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'Reconnect to the internet and try again.'**
  String get adminOfflineBody;

  /// No description provided for @adminErrorNotFound.
  ///
  /// In en, this message translates to:
  /// **'That record could not be found.'**
  String get adminErrorNotFound;

  /// No description provided for @adminErrorMfaRequired.
  ///
  /// In en, this message translates to:
  /// **'Two-factor authentication is required. Please verify again.'**
  String get adminErrorMfaRequired;

  /// No description provided for @adminErrorReasonRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a reason before changing this account.'**
  String get adminErrorReasonRequired;

  /// No description provided for @adminDashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get adminDashboardTitle;

  /// No description provided for @adminDashboardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Overview of users, donors, requests, and reports across Nepal.'**
  String get adminDashboardSubtitle;

  /// No description provided for @adminStatTotalUsers.
  ///
  /// In en, this message translates to:
  /// **'Total users'**
  String get adminStatTotalUsers;

  /// No description provided for @adminStatTotalDonors.
  ///
  /// In en, this message translates to:
  /// **'Donor profiles'**
  String get adminStatTotalDonors;

  /// No description provided for @adminStatVerifiedDonors.
  ///
  /// In en, this message translates to:
  /// **'Verified donors'**
  String get adminStatVerifiedDonors;

  /// No description provided for @adminStatUnverifiedDonors.
  ///
  /// In en, this message translates to:
  /// **'Unverified donors'**
  String get adminStatUnverifiedDonors;

  /// No description provided for @adminStatSuspendedUsers.
  ///
  /// In en, this message translates to:
  /// **'Suspended accounts'**
  String get adminStatSuspendedUsers;

  /// No description provided for @adminStatOpenRequests.
  ///
  /// In en, this message translates to:
  /// **'Open requests'**
  String get adminStatOpenRequests;

  /// No description provided for @adminStatOpenReports.
  ///
  /// In en, this message translates to:
  /// **'Open reports'**
  String get adminStatOpenReports;

  /// No description provided for @adminStatTotalDonations.
  ///
  /// In en, this message translates to:
  /// **'Completed donations'**
  String get adminStatTotalDonations;

  /// No description provided for @adminQuickActionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get adminQuickActionsTitle;

  /// No description provided for @adminManageDonors.
  ///
  /// In en, this message translates to:
  /// **'Manage donors'**
  String get adminManageDonors;

  /// No description provided for @adminReviewReports.
  ///
  /// In en, this message translates to:
  /// **'Review reports'**
  String get adminReviewReports;

  /// No description provided for @adminDonorsTitle.
  ///
  /// In en, this message translates to:
  /// **'Donors'**
  String get adminDonorsTitle;

  /// No description provided for @adminDonorsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Search and review donor accounts, verification, and suspension status.'**
  String get adminDonorsSubtitle;

  /// No description provided for @adminDonorsSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Search donors'**
  String get adminDonorsSearchLabel;

  /// No description provided for @adminDonorsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Name, email, or phone'**
  String get adminDonorsSearchHint;

  /// No description provided for @adminClearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get adminClearSearch;

  /// No description provided for @adminDonorsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No donors found'**
  String get adminDonorsEmptyTitle;

  /// No description provided for @adminDonorsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Try a different name, email, or phone number.'**
  String get adminDonorsEmptyBody;

  /// No description provided for @adminDonorsColumnDonor.
  ///
  /// In en, this message translates to:
  /// **'Donor'**
  String get adminDonorsColumnDonor;

  /// No description provided for @adminDonorsColumnContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get adminDonorsColumnContact;

  /// No description provided for @adminDonorsColumnBloodGroup.
  ///
  /// In en, this message translates to:
  /// **'Blood group'**
  String get adminDonorsColumnBloodGroup;

  /// No description provided for @adminDonorsColumnDistrict.
  ///
  /// In en, this message translates to:
  /// **'District'**
  String get adminDonorsColumnDistrict;

  /// No description provided for @adminDonorsColumnStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get adminDonorsColumnStatus;

  /// No description provided for @adminDonorsActionView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get adminDonorsActionView;

  /// No description provided for @adminDonorsUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unnamed donor'**
  String get adminDonorsUnknown;

  /// No description provided for @adminVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get adminVerified;

  /// No description provided for @adminUnverified.
  ///
  /// In en, this message translates to:
  /// **'Unverified'**
  String get adminUnverified;

  /// No description provided for @adminSuspended.
  ///
  /// In en, this message translates to:
  /// **'Suspended'**
  String get adminSuspended;

  /// No description provided for @adminActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get adminActive;

  /// No description provided for @adminNotProvided.
  ///
  /// In en, this message translates to:
  /// **'Not provided'**
  String get adminNotProvided;

  /// No description provided for @adminPreviousPage.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get adminPreviousPage;

  /// No description provided for @adminNextPage.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get adminNextPage;

  /// No description provided for @adminPageRange.
  ///
  /// In en, this message translates to:
  /// **'Showing {start}–{end} of {total}'**
  String adminPageRange(int start, int end, int total);

  /// No description provided for @adminPageRangeUnknown.
  ///
  /// In en, this message translates to:
  /// **'Showing {start}–{end}'**
  String adminPageRangeUnknown(int start, int end);

  /// No description provided for @adminPageNumber.
  ///
  /// In en, this message translates to:
  /// **'Page {page}'**
  String adminPageNumber(int page);

  /// No description provided for @adminUserTitle.
  ///
  /// In en, this message translates to:
  /// **'User details'**
  String get adminUserTitle;

  /// No description provided for @adminUserSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Review account status, donor verification, and access.'**
  String get adminUserSubtitle;

  /// No description provided for @adminUserIdLabel.
  ///
  /// In en, this message translates to:
  /// **'User ID'**
  String get adminUserIdLabel;

  /// No description provided for @adminUserBackToDonors.
  ///
  /// In en, this message translates to:
  /// **'Back to donors'**
  String get adminUserBackToDonors;

  /// No description provided for @adminUserProfileSection.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get adminUserProfileSection;

  /// No description provided for @adminUserDonorSection.
  ///
  /// In en, this message translates to:
  /// **'Donor profile'**
  String get adminUserDonorSection;

  /// No description provided for @adminUserFullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get adminUserFullName;

  /// No description provided for @adminUserEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get adminUserEmail;

  /// No description provided for @adminUserPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get adminUserPhone;

  /// No description provided for @adminUserRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get adminUserRole;

  /// No description provided for @adminUserJoined.
  ///
  /// In en, this message translates to:
  /// **'Joined'**
  String get adminUserJoined;

  /// No description provided for @adminUserAccountStatus.
  ///
  /// In en, this message translates to:
  /// **'Account status'**
  String get adminUserAccountStatus;

  /// No description provided for @adminUserRoleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get adminUserRoleAdmin;

  /// No description provided for @adminUserRoleUser.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get adminUserRoleUser;

  /// No description provided for @adminUserBloodGroup.
  ///
  /// In en, this message translates to:
  /// **'Blood group'**
  String get adminUserBloodGroup;

  /// No description provided for @adminUserDateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get adminUserDateOfBirth;

  /// No description provided for @adminUserDistrict.
  ///
  /// In en, this message translates to:
  /// **'District'**
  String get adminUserDistrict;

  /// No description provided for @adminUserAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available to donate'**
  String get adminUserAvailable;

  /// No description provided for @adminUserLastDonation.
  ///
  /// In en, this message translates to:
  /// **'Last donation'**
  String get adminUserLastDonation;

  /// No description provided for @adminUserConsentAt.
  ///
  /// In en, this message translates to:
  /// **'Consent recorded'**
  String get adminUserConsentAt;

  /// No description provided for @adminUserDonorUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated'**
  String get adminUserDonorUpdated;

  /// No description provided for @adminUserNoDonorProfile.
  ///
  /// In en, this message translates to:
  /// **'This account does not have a donor profile yet.'**
  String get adminUserNoDonorProfile;

  /// No description provided for @adminUserVerifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Donor verification'**
  String get adminUserVerifyTitle;

  /// No description provided for @adminUserVerifyBody.
  ///
  /// In en, this message translates to:
  /// **'Verified donors can receive matching requests.'**
  String get adminUserVerifyBody;

  /// No description provided for @adminUserVerifyAction.
  ///
  /// In en, this message translates to:
  /// **'Verify donor'**
  String get adminUserVerifyAction;

  /// No description provided for @adminUserUnverifyAction.
  ///
  /// In en, this message translates to:
  /// **'Remove verification'**
  String get adminUserUnverifyAction;

  /// No description provided for @adminUserVerifySuccess.
  ///
  /// In en, this message translates to:
  /// **'Donor verified.'**
  String get adminUserVerifySuccess;

  /// No description provided for @adminUserUnverifySuccess.
  ///
  /// In en, this message translates to:
  /// **'Donor verification removed.'**
  String get adminUserUnverifySuccess;

  /// No description provided for @adminUserSuspendSection.
  ///
  /// In en, this message translates to:
  /// **'Account access'**
  String get adminUserSuspendSection;

  /// No description provided for @adminUserSuspendBody.
  ///
  /// In en, this message translates to:
  /// **'Suspending an account blocks the user from signing in and using the app.'**
  String get adminUserSuspendBody;

  /// No description provided for @adminUserSuspendAction.
  ///
  /// In en, this message translates to:
  /// **'Suspend account'**
  String get adminUserSuspendAction;

  /// No description provided for @adminUserUnsuspendAction.
  ///
  /// In en, this message translates to:
  /// **'Restore account'**
  String get adminUserUnsuspendAction;

  /// No description provided for @adminUserSuspendDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Suspend this account?'**
  String get adminUserSuspendDialogTitle;

  /// No description provided for @adminUserSuspendDialogBody.
  ///
  /// In en, this message translates to:
  /// **'The user will immediately lose access to the app. This is recorded in the audit log.'**
  String get adminUserSuspendDialogBody;

  /// No description provided for @adminUserUnsuspendDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore this account?'**
  String get adminUserUnsuspendDialogTitle;

  /// No description provided for @adminUserUnsuspendDialogBody.
  ///
  /// In en, this message translates to:
  /// **'The user will be able to sign in and use the app again.'**
  String get adminUserUnsuspendDialogBody;

  /// No description provided for @adminUserReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get adminUserReasonLabel;

  /// No description provided for @adminUserReasonHint.
  ///
  /// In en, this message translates to:
  /// **'Why is this account being suspended?'**
  String get adminUserReasonHint;

  /// No description provided for @adminUserRestoreReasonHint.
  ///
  /// In en, this message translates to:
  /// **'Why is access being restored?'**
  String get adminUserRestoreReasonHint;

  /// No description provided for @adminUserSuspendConfirm.
  ///
  /// In en, this message translates to:
  /// **'Suspend'**
  String get adminUserSuspendConfirm;

  /// No description provided for @adminUserUnsuspendConfirm.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get adminUserUnsuspendConfirm;

  /// No description provided for @adminUserSuspendSuccess.
  ///
  /// In en, this message translates to:
  /// **'Account suspended.'**
  String get adminUserSuspendSuccess;

  /// No description provided for @adminUserUnsuspendSuccess.
  ///
  /// In en, this message translates to:
  /// **'Account restored.'**
  String get adminUserUnsuspendSuccess;

  /// No description provided for @adminYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get adminYes;

  /// No description provided for @adminNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get adminNo;

  /// No description provided for @adminReportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Safety reports'**
  String get adminReportsTitle;

  /// No description provided for @adminReportsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Review reports from the community and record outcomes.'**
  String get adminReportsSubtitle;

  /// No description provided for @adminReportsFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get adminReportsFilterAll;

  /// No description provided for @adminReportsFilterOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get adminReportsFilterOpen;

  /// No description provided for @adminReportsFilterReviewed.
  ///
  /// In en, this message translates to:
  /// **'Reviewed'**
  String get adminReportsFilterReviewed;

  /// No description provided for @adminReportsFilterDismissed.
  ///
  /// In en, this message translates to:
  /// **'Dismissed'**
  String get adminReportsFilterDismissed;

  /// No description provided for @adminDonorsFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get adminDonorsFilterAll;

  /// No description provided for @adminDonorsFilterVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get adminDonorsFilterVerified;

  /// No description provided for @adminDonorsFilterUnverified.
  ///
  /// In en, this message translates to:
  /// **'Unverified'**
  String get adminDonorsFilterUnverified;

  /// No description provided for @adminReportsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No reports here'**
  String get adminReportsEmptyTitle;

  /// No description provided for @adminReportsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'There are no reports matching this filter.'**
  String get adminReportsEmptyBody;

  /// No description provided for @adminReportsColumnReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get adminReportsColumnReport;

  /// No description provided for @adminReportsColumnReporter.
  ///
  /// In en, this message translates to:
  /// **'Reporter'**
  String get adminReportsColumnReporter;

  /// No description provided for @adminReportsColumnTarget.
  ///
  /// In en, this message translates to:
  /// **'Reported user'**
  String get adminReportsColumnTarget;

  /// No description provided for @adminReportsColumnStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get adminReportsColumnStatus;

  /// No description provided for @adminReportsColumnCreated.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get adminReportsColumnCreated;

  /// No description provided for @adminReportDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Report details'**
  String get adminReportDetailTitle;

  /// No description provided for @adminReportBackToReports.
  ///
  /// In en, this message translates to:
  /// **'Back to reports'**
  String get adminReportBackToReports;

  /// No description provided for @adminReportReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get adminReportReason;

  /// No description provided for @adminReportDetails.
  ///
  /// In en, this message translates to:
  /// **'Reported details'**
  String get adminReportDetails;

  /// No description provided for @adminReportDetailsNone.
  ///
  /// In en, this message translates to:
  /// **'No additional details were provided.'**
  String get adminReportDetailsNone;

  /// No description provided for @adminReportReporter.
  ///
  /// In en, this message translates to:
  /// **'Reporter'**
  String get adminReportReporter;

  /// No description provided for @adminReportTarget.
  ///
  /// In en, this message translates to:
  /// **'Reported user'**
  String get adminReportTarget;

  /// No description provided for @adminReportRequest.
  ///
  /// In en, this message translates to:
  /// **'Related request'**
  String get adminReportRequest;

  /// No description provided for @adminReportRequestNone.
  ///
  /// In en, this message translates to:
  /// **'No request linked.'**
  String get adminReportRequestNone;

  /// No description provided for @adminReportSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get adminReportSubmitted;

  /// No description provided for @adminReportStatusSection.
  ///
  /// In en, this message translates to:
  /// **'Review outcome'**
  String get adminReportStatusSection;

  /// No description provided for @adminReportStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get adminReportStatusLabel;

  /// No description provided for @adminReportNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Internal note'**
  String get adminReportNoteLabel;

  /// No description provided for @adminReportNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Add context for other admins (optional)'**
  String get adminReportNoteHint;

  /// No description provided for @adminReportSaveAction.
  ///
  /// In en, this message translates to:
  /// **'Save outcome'**
  String get adminReportSaveAction;

  /// No description provided for @adminReportSaveSuccess.
  ///
  /// In en, this message translates to:
  /// **'Report outcome saved.'**
  String get adminReportSaveSuccess;

  /// No description provided for @adminReportNoName.
  ///
  /// In en, this message translates to:
  /// **'Unknown user'**
  String get adminReportNoName;

  /// No description provided for @adminReportDetailSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Review the report and record an outcome.'**
  String get adminReportDetailSubtitle;

  /// No description provided for @adminReportDetailBack.
  ///
  /// In en, this message translates to:
  /// **'Back to reports'**
  String get adminReportDetailBack;

  /// No description provided for @adminReportDetailReason.
  ///
  /// In en, this message translates to:
  /// **'Report reason and details'**
  String get adminReportDetailReason;

  /// No description provided for @adminReportDetailRequest.
  ///
  /// In en, this message translates to:
  /// **'Related request'**
  String get adminReportDetailRequest;

  /// No description provided for @adminReportDetailPeople.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get adminReportDetailPeople;

  /// No description provided for @adminReportDetailDecision.
  ///
  /// In en, this message translates to:
  /// **'Review outcome'**
  String get adminReportDetailDecision;

  /// No description provided for @adminReportDetailNote.
  ///
  /// In en, this message translates to:
  /// **'Internal admin note'**
  String get adminReportDetailNote;

  /// No description provided for @adminReportActionReviewed.
  ///
  /// In en, this message translates to:
  /// **'Mark reviewed'**
  String get adminReportActionReviewed;

  /// No description provided for @adminReportActionDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get adminReportActionDismiss;

  /// No description provided for @adminReportActionReopen.
  ///
  /// In en, this message translates to:
  /// **'Reopen'**
  String get adminReportActionReopen;

  /// No description provided for @adminAuditTitle.
  ///
  /// In en, this message translates to:
  /// **'Audit log'**
  String get adminAuditTitle;

  /// No description provided for @adminAuditSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A record of sensitive admin actions.'**
  String get adminAuditSubtitle;

  /// No description provided for @adminAuditEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No audit entries yet'**
  String get adminAuditEmptyTitle;

  /// No description provided for @adminAuditEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Admin actions will appear here.'**
  String get adminAuditEmptyBody;

  /// No description provided for @adminAuditColumnAction.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get adminAuditColumnAction;

  /// No description provided for @adminAuditColumnAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get adminAuditColumnAdmin;

  /// No description provided for @adminAuditColumnTarget.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get adminAuditColumnTarget;

  /// No description provided for @adminAuditColumnDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get adminAuditColumnDetails;

  /// No description provided for @adminAuditColumnTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get adminAuditColumnTime;

  /// No description provided for @adminAuditUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get adminAuditUnknown;

  /// No description provided for @adminAuditSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get adminAuditSystem;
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
