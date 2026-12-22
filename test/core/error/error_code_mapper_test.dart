import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/l10n/app_localizations_en.dart';
import 'package:blood_donor_finder/l10n/app_localizations_ne.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final en = AppLocalizationsEn();
  final ne = AppLocalizationsNe();

  group('ErrorCodeMapper', () {
    test('maps every known backend error code to its English message', () {
      expect(
        ErrorCodeMapper.map(BackendErrorCode.requestFull, en),
        en.errorRequestFull,
      );
      expect(
        ErrorCodeMapper.map(BackendErrorCode.notAllowed, en),
        en.errorNotAllowed,
      );
      expect(
        ErrorCodeMapper.map(BackendErrorCode.rateLimited, en),
        en.errorRateLimited,
      );
      expect(
        ErrorCodeMapper.map(BackendErrorCode.phoneRequired, en),
        en.errorPhoneRequired,
      );
      expect(
        ErrorCodeMapper.map(BackendErrorCode.invalidUnits, en),
        en.errorInvalidUnits,
      );
      expect(
        ErrorCodeMapper.map(BackendErrorCode.hospitalRequired, en),
        en.errorHospitalRequired,
      );
      expect(
        ErrorCodeMapper.map(BackendErrorCode.invalidHospitalName, en),
        en.errorInvalidHospitalName,
      );
      expect(
        ErrorCodeMapper.map(BackendErrorCode.neededByRequired, en),
        en.errorNeededByRequired,
      );
      expect(
        ErrorCodeMapper.map(BackendErrorCode.neededByTooSoon, en),
        en.errorNeededByTooSoon,
      );
      expect(
        ErrorCodeMapper.map(BackendErrorCode.neededByTooFar, en),
        en.errorNeededByTooFar,
      );
      expect(
        ErrorCodeMapper.map(BackendErrorCode.hospitalLocationRequired, en),
        en.errorHospitalLocationRequired,
      );
      expect(
        ErrorCodeMapper.map(BackendErrorCode.noteTooLong, en),
        en.errorNoteTooLong,
      );
      expect(
        ErrorCodeMapper.map(BackendErrorCode.mustBe18, en),
        en.errorMustBe18,
      );
      expect(
        ErrorCodeMapper.map(BackendErrorCode.accountSuspended, en),
        en.errorAccountSuspended,
      );
      expect(
        ErrorCodeMapper.map(BackendErrorCode.requestClosed, en),
        en.errorRequestClosed,
      );
      expect(
        ErrorCodeMapper.map(BackendErrorCode.alreadyResponded, en),
        en.errorAlreadyResponded,
      );
      expect(
        ErrorCodeMapper.map(BackendErrorCode.invalidEmail, en),
        en.errorInvalidEmail,
      );
      expect(
        ErrorCodeMapper.map(BackendErrorCode.otpInvalid, en),
        en.errorOtpInvalid,
      );
      expect(
        ErrorCodeMapper.map(BackendErrorCode.otpExpired, en),
        en.errorOtpExpired,
      );
      expect(
        ErrorCodeMapper.map(BackendErrorCode.tooManyRequests, en),
        en.errorTooManyRequests,
      );
      expect(
        ErrorCodeMapper.map(BackendErrorCode.phoneInvalid, en),
        en.errorPhoneInvalid,
      );
      expect(
        ErrorCodeMapper.map(BackendErrorCode.phoneTaken, en),
        en.errorPhoneTaken,
      );
      expect(
        ErrorCodeMapper.map(BackendErrorCode.nameRequired, en),
        en.errorNameRequired,
      );
      expect(
        ErrorCodeMapper.map(BackendErrorCode.networkError, en),
        en.errorNetwork,
      );
      expect(
        ErrorCodeMapper.map(BackendErrorCode.consentRequired, en),
        en.errorConsentRequired,
      );
      expect(
        ErrorCodeMapper.map(BackendErrorCode.invalidLocation, en),
        en.errorInvalidLocation,
      );
      expect(
        ErrorCodeMapper.map(BackendErrorCode.invalidDate, en),
        en.errorInvalidDate,
      );
      expect(
        ErrorCodeMapper.map(BackendErrorCode.districtRequired, en),
        en.errorDistrictRequired,
      );
      expect(
        ErrorCodeMapper.map(BackendErrorCode.notAuthenticated, en),
        en.errorNotAuthenticated,
      );
      expect(
        ErrorCodeMapper.map(BackendErrorCode.locationServicesDisabled, en),
        en.errorLocationServicesDisabled,
      );
      expect(
        ErrorCodeMapper.map(BackendErrorCode.locationPermissionDenied, en),
        en.errorLocationPermissionDenied,
      );
      expect(
        ErrorCodeMapper.map(
          BackendErrorCode.locationPermissionDeniedForever,
          en,
        ),
        en.errorLocationPermissionDeniedForever,
      );
      expect(
        ErrorCodeMapper.map(BackendErrorCode.locationUnavailable, en),
        en.errorLocationUnavailable,
      );
      expect(
        ErrorCodeMapper.map(BackendErrorCode.bloodGroupRequired, en),
        en.errorBloodGroupRequired,
      );
      expect(
        ErrorCodeMapper.map(BackendErrorCode.dateOfBirthRequired, en),
        en.errorDobRequired,
      );
      expect(
        ErrorCodeMapper.map(BackendErrorCode.locationRequired, en),
        en.errorLocationRequired,
      );
    });

    test('maps every known backend error code in both languages', () {
      for (final code in BackendErrorCode.all) {
        expect(ErrorCodeMapper.map(code, en), isNot(equals(en.errorUnknown)));
        expect(ErrorCodeMapper.map(code, ne), isNot(equals(ne.errorUnknown)));
      }
    });

    test('maps every known backend error code to its Nepali message', () {
      for (final code in BackendErrorCode.all) {
        final message = ErrorCodeMapper.map(code, ne);
        expect(message, isNotEmpty);
        expect(message, isNot(equals(ne.errorUnknown)));
      }
    });

    test('falls back to errorUnknown for unknown or null codes', () {
      expect(ErrorCodeMapper.map(null, en), en.errorUnknown);
      expect(ErrorCodeMapper.map('', en), en.errorUnknown);
      expect(ErrorCodeMapper.map('some_unexpected_code', en), en.errorUnknown);
      expect(ErrorCodeMapper.map('some_unexpected_code', ne), ne.errorUnknown);
    });

    test('normalizes whitespace and case on incoming error codes', () {
      expect(ErrorCodeMapper.map('  REQUEST_FULL ', en), en.errorRequestFull);
    });
  });
}
