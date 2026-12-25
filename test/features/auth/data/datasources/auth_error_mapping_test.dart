import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/exceptions.dart'
    as app_exceptions;
import 'package:blood_donor_finder/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:blood_donor_finder/features/auth/data/datasources/profile_remote_data_source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('mapSupabaseAuthException', () {
    test('maps retryable fetch errors to NetworkException', () {
      final mapped = mapSupabaseAuthException(
        AuthRetryableFetchException(message: 'connection failed'),
      );

      expect(mapped, isA<app_exceptions.NetworkException>());
    });

    test('maps network-like messages without a status to NetworkException', () {
      final mapped = mapSupabaseAuthException(
        const AuthException('SocketException: failed host lookup'),
      );

      expect(mapped, isA<app_exceptions.NetworkException>());
    });

    test('maps HTTP 429 to too_many_requests', () {
      final mapped = mapSupabaseAuthException(
        const AuthException('rate limit', statusCode: '429'),
      );

      expect(mapped, isA<app_exceptions.AuthException>());
      expect(
        (mapped as app_exceptions.AuthException).code,
        BackendErrorCode.tooManyRequests,
      );
    });

    test('maps rate limit error codes to too_many_requests', () {
      for (final code in [
        'over_request_rate_limit',
        'over_email_send_rate_limit',
        'over_sms_send_rate_limit',
        'rate_limited',
      ]) {
        final mapped = mapSupabaseAuthException(
          AuthException('slow down', code: code),
        );
        expect(
          (mapped as app_exceptions.AuthException).code,
          BackendErrorCode.tooManyRequests,
        );
      }
    });

    test('maps otp_expired to otp_expired', () {
      final mapped = mapSupabaseAuthException(
        const AuthException('Token has expired', code: 'otp_expired'),
      );

      expect(
        (mapped as app_exceptions.AuthException).code,
        BackendErrorCode.otpExpired,
      );
    });

    test('maps otp_expired with an invalid-token message to otp_invalid', () {
      final mapped = mapSupabaseAuthException(
        const AuthException('Invalid token: OTP expired', code: 'otp_expired'),
      );

      expect(
        (mapped as app_exceptions.AuthException).code,
        BackendErrorCode.otpInvalid,
      );
    });

    test('maps invalid OTP codes to otp_invalid', () {
      for (final code in [
        'invalid_otp',
        'invalid_credentials',
        'otp_disabled',
      ]) {
        final mapped = mapSupabaseAuthException(
          AuthException('wrong code', code: code),
        );
        expect(
          (mapped as app_exceptions.AuthException).code,
          BackendErrorCode.otpInvalid,
        );
      }
    });

    test('maps invalid password credentials to invalid_credentials', () {
      final mapped = mapSupabaseAuthException(
        const AuthException(
          'Invalid login credentials',
          code: 'invalid_credentials',
        ),
        isPasswordSignIn: true,
      );

      expect(
        mapped,
        isA<app_exceptions.AuthException>().having(
          (exception) => exception.code,
          'code',
          BackendErrorCode.invalidCredentials,
        ),
      );
    });

    test('maps an incorrect-code message to otp_invalid', () {
      final mapped = mapSupabaseAuthException(
        const AuthException('The code is incorrect'),
      );

      expect(
        (mapped as app_exceptions.AuthException).code,
        BackendErrorCode.otpInvalid,
      );
    });

    test('maps invalid email errors to invalid_email', () {
      final byCode = mapSupabaseAuthException(
        const AuthException('bad email', code: 'email_address_invalid'),
      );
      final byMessage = mapSupabaseAuthException(
        const AuthException('Email address is invalid'),
      );

      expect(
        (byCode as app_exceptions.AuthException).code,
        BackendErrorCode.invalidEmail,
      );
      expect(
        (byMessage as app_exceptions.AuthException).code,
        BackendErrorCode.invalidEmail,
      );
    });

    test('keeps an unknown code and returns null when no code is present', () {
      final withCode = mapSupabaseAuthException(
        const AuthException('weird', code: 'some_new_code'),
      );
      final withoutCode = mapSupabaseAuthException(
        const AuthException('plain error'),
      );

      expect((withCode as app_exceptions.AuthException).code, 'some_new_code');
      expect((withoutCode as app_exceptions.AuthException).code, isNull);
    });
  });

  group('mapProfilePostgrestException', () {
    test('maps unique phone violations to phone_taken', () {
      final mapped = mapProfilePostgrestException(
        const PostgrestException(
          message: 'duplicate key value violates unique constraint',
          code: '23505',
          details: 'Key (phone)=(+9779812345678) already exists.',
        ),
      );

      expect(mapped, isA<app_exceptions.ServerException>());
      expect(
        (mapped as app_exceptions.ServerException).code,
        BackendErrorCode.phoneTaken,
      );
    });

    test('maps phone check violations to phone_invalid', () {
      final mapped = mapProfilePostgrestException(
        const PostgrestException(
          message: 'new row violates check constraint',
          code: '23514',
          details: 'profiles_phone_format',
        ),
      );

      expect(
        (mapped as app_exceptions.ServerException).code,
        BackendErrorCode.phoneInvalid,
      );
    });

    test('maps permission errors to not_allowed', () {
      final mapped = mapProfilePostgrestException(
        const PostgrestException(message: 'permission denied', code: '42501'),
      );

      expect(
        (mapped as app_exceptions.ServerException).code,
        BackendErrorCode.notAllowed,
      );
    });

    test('keeps other Postgres codes and falls back to server_error', () {
      final otherCode = mapProfilePostgrestException(
        const PostgrestException(message: 'fk violation', code: '23503'),
      );
      final noCode = mapProfilePostgrestException(
        const PostgrestException(message: 'unknown failure'),
      );

      expect((otherCode as app_exceptions.ServerException).code, '23503');
      expect((noCode as app_exceptions.ServerException).code, 'server_error');
    });
  });
}
