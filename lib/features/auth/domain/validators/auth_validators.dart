import 'package:blood_donor_finder/core/error/error_code_mapper.dart';

/// Pure input validation rules for the email OTP and profile completion flows.
abstract final class AuthValidators {
  static const int otpLength = 6;
  static const int localPhoneLength = 10;
  static const int fullNameMinLength = 2;
  static const int fullNameMaxLength = 60;
  static const int passwordMinLength = 8;

  static const String phonePrefix = '+977';

  static final RegExp _emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
  static final RegExp _otpRegex = RegExp(r'^\d{6}$');
  static final RegExp _localPhoneRegex = RegExp(r'^9\d{9}$');

  /// Trims and lowercases an email for consistent OTP requests.
  static String normalizeEmail(String input) => input.trim().toLowerCase();

  /// Returns [BackendErrorCode.invalidEmail] or `null` when valid.
  static String? validateEmail(String input) {
    final email = normalizeEmail(input);
    return _emailRegex.hasMatch(email) ? null : BackendErrorCode.invalidEmail;
  }

  /// Returns [BackendErrorCode.otpInvalid] or `null` when [input] is 6 digits.
  static String? validateOtp(String input) {
    return _otpRegex.hasMatch(input.trim())
        ? null
        : BackendErrorCode.otpInvalid;
  }

  static String? validatePassword(String input) {
    if (input.isEmpty) {
      return BackendErrorCode.passwordRequired;
    }
    return input.length >= passwordMinLength
        ? null
        : BackendErrorCode.passwordTooShort;
  }

  static String? validatePasswordConfirmation(
    String password,
    String confirmation,
  ) {
    if (confirmation.isEmpty) {
      return BackendErrorCode.passwordRequired;
    }
    return password == confirmation ? null : BackendErrorCode.passwordMismatch;
  }

  /// Returns [BackendErrorCode.nameRequired] or `null` when non-empty.
  static String? validateFullName(String input) {
    return input.trim().isEmpty ? BackendErrorCode.nameRequired : null;
  }

  /// Validates an editable account name between 2 and 60 characters.
  static String? validateAccountName(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) {
      return BackendErrorCode.nameRequired;
    }
    if (trimmed.length < fullNameMinLength ||
        trimmed.length > fullNameMaxLength) {
      return BackendErrorCode.nameInvalid;
    }
    return null;
  }

  /// Validates the local 10-digit Nepali mobile number (`98XXXXXXXX`).
  static String? validateLocalPhone(String input) {
    return _localPhoneRegex.hasMatch(input.trim())
        ? null
        : BackendErrorCode.phoneInvalid;
  }

  /// Converts a valid local number into the stored `+9779XXXXXXXXX` format.
  static String toStoredPhone(String localInput) =>
      '$phonePrefix${localInput.trim()}';
}
