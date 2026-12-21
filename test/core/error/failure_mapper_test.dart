import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/failure_mapper.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/l10n/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final en = AppLocalizationsEn();

  group('errorCodeOf', () {
    test('reads codes from auth and server failures', () {
      expect(
        errorCodeOf(const AuthFailure('x', BackendErrorCode.otpExpired)),
        BackendErrorCode.otpExpired,
      );
      expect(
        errorCodeOf(const ServerFailure(code: BackendErrorCode.phoneTaken)),
        BackendErrorCode.phoneTaken,
      );
    });

    test('maps network failures to network_error', () {
      expect(
        errorCodeOf(const NetworkFailure()),
        BackendErrorCode.networkError,
      );
    });

    test('returns null for failures without a code', () {
      expect(errorCodeOf(const ValidationFailure()), isNull);
      expect(errorCodeOf(const UnknownFailure()), isNull);
      expect(errorCodeOf(const AuthFailure()), isNull);
    });
  });

  group('failureMessage', () {
    test('maps coded failures to localized messages', () {
      expect(
        failureMessage(
          const AuthFailure('x', BackendErrorCode.tooManyRequests),
          en,
        ),
        en.errorTooManyRequests,
      );
      expect(failureMessage(const NetworkFailure(), en), en.errorNetwork);
    });

    test('falls back to errorUnknown', () {
      expect(failureMessage(const UnknownFailure(), en), en.errorUnknown);
      expect(failureMessage(const AuthFailure(), en), en.errorUnknown);
    });
  });
}
