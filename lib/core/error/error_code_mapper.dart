import 'package:blood_donor_finder/l10n/app_localizations.dart';

/// Known backend RPC / database error codes.
abstract final class BackendErrorCode {
  static const String requestFull = 'request_full';
  static const String notAllowed = 'not_allowed';
  static const String rateLimited = 'rate_limited';
  static const String phoneRequired = 'phone_required';
  static const String invalidUnits = 'invalid_units';
  static const String hospitalRequired = 'hospital_required';
  static const String invalidHospitalName = 'invalid_hospital_name';
  static const String neededByRequired = 'needed_by_required';
  static const String neededByTooSoon = 'needed_by_too_soon';
  static const String neededByTooFar = 'needed_by_too_far';
  static const String hospitalLocationRequired = 'hospital_location_required';
  static const String noteTooLong = 'note_too_long';
  static const String mustBe18 = 'must_be_18';
  static const String consentRequired = 'consent_required';
  static const String invalidLocation = 'invalid_location';
  static const String invalidDate = 'invalid_date';
  static const String districtRequired = 'district_required';
  static const String notAuthenticated = 'not_authenticated';
  static const String locationServicesDisabled = 'location_services_disabled';
  static const String locationPermissionDenied = 'location_permission_denied';
  static const String locationPermissionDeniedForever =
      'location_permission_denied_forever';
  static const String locationUnavailable = 'location_unavailable';
  static const String bloodGroupRequired = 'blood_group_required';
  static const String dateOfBirthRequired = 'date_of_birth_required';
  static const String locationRequired = 'location_required';
  static const String accountSuspended = 'account_suspended';
  static const String requestClosed = 'request_closed';
  static const String invalidStatus = 'invalid_status';
  static const String requestNotFound = 'request_not_found';
  static const String matchNotFound = 'match_not_found';
  static const String alreadyResponded = 'already_responded';
  static const String invalidEmail = 'invalid_email';
  static const String otpInvalid = 'otp_invalid';
  static const String otpExpired = 'otp_expired';
  static const String tooManyRequests = 'too_many_requests';
  static const String phoneInvalid = 'phone_invalid';
  static const String phoneTaken = 'phone_taken';
  static const String nameRequired = 'name_required';
  static const String nameInvalid = 'name_invalid';
  static const String deleteAccountFailed = 'delete_account_failed';
  static const String invalidReason = 'invalid_reason';
  static const String detailsTooLong = 'details_too_long';
  static const String alreadyReported = 'already_reported';
  static const String linkOpenFailed = 'link_open_failed';
  static const String networkError = 'network_error';
  static const String notFound = 'not_found';
  static const String mfaRequired = 'mfa_required';
  static const String reasonRequired = 'reason_required';
  static const String passwordRequired = 'password_required';
  static const String passwordTooShort = 'password_too_short';
  static const String passwordMismatch = 'password_mismatch';
  static const String invalidCredentials = 'invalid_credentials';
  static const String serverError = 'server_error';

  static const List<String> all = [
    requestFull,
    notAllowed,
    rateLimited,
    phoneRequired,
    invalidUnits,
    hospitalRequired,
    invalidHospitalName,
    neededByRequired,
    neededByTooSoon,
    neededByTooFar,
    hospitalLocationRequired,
    noteTooLong,
    mustBe18,
    consentRequired,
    invalidLocation,
    invalidDate,
    districtRequired,
    notAuthenticated,
    locationServicesDisabled,
    locationPermissionDenied,
    locationPermissionDeniedForever,
    locationUnavailable,
    bloodGroupRequired,
    dateOfBirthRequired,
    locationRequired,
    accountSuspended,
    requestClosed,
    invalidStatus,
    requestNotFound,
    matchNotFound,
    alreadyResponded,
    invalidEmail,
    otpInvalid,
    otpExpired,
    tooManyRequests,
    phoneInvalid,
    phoneTaken,
    nameRequired,
    nameInvalid,
    deleteAccountFailed,
    invalidReason,
    detailsTooLong,
    alreadyReported,
    linkOpenFailed,
    networkError,
    notFound,
    mfaRequired,
    reasonRequired,
    passwordRequired,
    passwordTooShort,
    passwordMismatch,
    invalidCredentials,
  ];
}

/// Maps backend error codes to localized user-facing messages.
abstract final class ErrorCodeMapper {
  static String map(String? code, AppLocalizations l10n) {
    final normalized = code?.trim().toLowerCase();
    return switch (normalized) {
      BackendErrorCode.requestFull => l10n.errorRequestFull,
      BackendErrorCode.notAllowed => l10n.errorNotAllowed,
      BackendErrorCode.rateLimited => l10n.errorRateLimited,
      BackendErrorCode.phoneRequired => l10n.errorPhoneRequired,
      BackendErrorCode.invalidUnits => l10n.errorInvalidUnits,
      BackendErrorCode.hospitalRequired => l10n.errorHospitalRequired,
      BackendErrorCode.invalidHospitalName => l10n.errorInvalidHospitalName,
      BackendErrorCode.neededByRequired => l10n.errorNeededByRequired,
      BackendErrorCode.neededByTooSoon => l10n.errorNeededByTooSoon,
      BackendErrorCode.neededByTooFar => l10n.errorNeededByTooFar,
      BackendErrorCode.hospitalLocationRequired =>
        l10n.errorHospitalLocationRequired,
      BackendErrorCode.noteTooLong => l10n.errorNoteTooLong,
      BackendErrorCode.mustBe18 => l10n.errorMustBe18,
      BackendErrorCode.consentRequired => l10n.errorConsentRequired,
      BackendErrorCode.invalidLocation => l10n.errorInvalidLocation,
      BackendErrorCode.invalidDate => l10n.errorInvalidDate,
      BackendErrorCode.districtRequired => l10n.errorDistrictRequired,
      BackendErrorCode.notAuthenticated => l10n.errorNotAuthenticated,
      BackendErrorCode.locationServicesDisabled =>
        l10n.errorLocationServicesDisabled,
      BackendErrorCode.locationPermissionDenied =>
        l10n.errorLocationPermissionDenied,
      BackendErrorCode.locationPermissionDeniedForever =>
        l10n.errorLocationPermissionDeniedForever,
      BackendErrorCode.locationUnavailable => l10n.errorLocationUnavailable,
      BackendErrorCode.bloodGroupRequired => l10n.errorBloodGroupRequired,
      BackendErrorCode.dateOfBirthRequired => l10n.errorDobRequired,
      BackendErrorCode.locationRequired => l10n.errorLocationRequired,
      BackendErrorCode.accountSuspended => l10n.errorAccountSuspended,
      BackendErrorCode.requestClosed => l10n.errorRequestClosed,
      BackendErrorCode.invalidStatus => l10n.errorInvalidStatus,
      BackendErrorCode.requestNotFound => l10n.errorRequestNotFound,
      BackendErrorCode.matchNotFound => l10n.errorMatchNotFound,
      BackendErrorCode.alreadyResponded => l10n.errorAlreadyResponded,
      BackendErrorCode.invalidEmail => l10n.errorInvalidEmail,
      BackendErrorCode.otpInvalid => l10n.errorOtpInvalid,
      BackendErrorCode.otpExpired => l10n.errorOtpExpired,
      BackendErrorCode.tooManyRequests => l10n.errorTooManyRequests,
      BackendErrorCode.phoneInvalid => l10n.errorPhoneInvalid,
      BackendErrorCode.phoneTaken => l10n.errorPhoneTaken,
      BackendErrorCode.nameRequired => l10n.errorNameRequired,
      BackendErrorCode.nameInvalid => l10n.errorNameInvalid,
      BackendErrorCode.deleteAccountFailed => l10n.errorDeleteAccountFailed,
      BackendErrorCode.invalidReason => l10n.safetyErrorInvalidReason,
      BackendErrorCode.detailsTooLong => l10n.safetyErrorDetailsTooLong,
      BackendErrorCode.alreadyReported => l10n.safetyErrorAlreadyReported,
      BackendErrorCode.linkOpenFailed => l10n.errorLinkOpenFailed,
      BackendErrorCode.networkError => l10n.errorNetwork,
      BackendErrorCode.notFound => l10n.adminErrorNotFound,
      BackendErrorCode.mfaRequired => l10n.adminErrorMfaRequired,
      BackendErrorCode.reasonRequired => l10n.adminErrorReasonRequired,
      BackendErrorCode.passwordRequired => l10n.authPasswordRequired,
      BackendErrorCode.passwordTooShort => l10n.authPasswordTooShort,
      BackendErrorCode.passwordMismatch => l10n.authPasswordMismatch,
      BackendErrorCode.invalidCredentials => l10n.authInvalidCredentials,
      BackendErrorCode.serverError => l10n.errorUnknown,
      _ => l10n.errorUnknown,
    };
  }
}
