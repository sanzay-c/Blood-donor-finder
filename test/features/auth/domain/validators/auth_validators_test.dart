import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/features/auth/domain/validators/auth_validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('normalizeEmail', () {
    test('trims and lowercases', () {
      expect(
        AuthValidators.normalizeEmail('  Donor@Example.COM '),
        'donor@example.com',
      );
    });
  });

  group('validateEmail', () {
    test('accepts a normal email address', () {
      expect(AuthValidators.validateEmail('donor@example.com'), isNull);
      expect(AuthValidators.validateEmail('  A@B.CO '), isNull);
    });

    test('rejects empty and malformed addresses', () {
      for (final input in [
        '',
        'donor',
        'donor@',
        '@example.com',
        'a b@c.com',
      ]) {
        expect(
          AuthValidators.validateEmail(input),
          BackendErrorCode.invalidEmail,
        );
      }
    });
  });

  group('validateOtp', () {
    test('accepts exactly six digits', () {
      expect(AuthValidators.validateOtp('123456'), isNull);
      expect(AuthValidators.validateOtp(' 654321 '), isNull);
    });

    test('rejects short, long, and non-digit codes', () {
      for (final input in ['12345', '1234567', '12345a', '']) {
        expect(AuthValidators.validateOtp(input), BackendErrorCode.otpInvalid);
      }
    });
  });

  group('validateFullName', () {
    test('accepts a non-empty trimmed name', () {
      expect(AuthValidators.validateFullName('Asha Rai'), isNull);
      expect(AuthValidators.validateFullName('  Asha  '), isNull);
    });

    test('rejects blank input', () {
      expect(
        AuthValidators.validateFullName('   '),
        BackendErrorCode.nameRequired,
      );
    });
  });

  group('validateLocalPhone', () {
    test('accepts a 10-digit number starting with 9', () {
      expect(AuthValidators.validateLocalPhone('9812345678'), isNull);
      expect(AuthValidators.validateLocalPhone(' 9812345678 '), isNull);
    });

    test('rejects wrong length or prefix', () {
      for (final input in [
        '',
        '981234567',
        '98123456789',
        '8812345678',
        '7712345678',
        '98123456ab',
      ]) {
        expect(
          AuthValidators.validateLocalPhone(input),
          BackendErrorCode.phoneInvalid,
        );
      }
    });
  });

  group('toStoredPhone', () {
    test('adds the +977 prefix', () {
      expect(AuthValidators.toStoredPhone('9812345678'), '+9779812345678');
      expect(AuthValidators.toStoredPhone(' 9812345678 '), '+9779812345678');
    });
  });
}
