import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/exceptions.dart'
    as app_exceptions;
import 'package:blood_donor_finder/features/auth/domain/entities/app_user.dart';
import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Remote authentication operations.
abstract interface class AuthRemoteDataSource {
  Future<void> sendEmailOtp(String email, {required bool shouldCreateUser});

  Future<AppUser> verifyEmailOtp({
    required String email,
    required String token,
  });

  Future<AppUser> signInWithPassword({
    required String email,
    required String password,
  });

  Future<void> updatePassword(String password);

  Future<void> signOut();

  Stream<AppUser?> watchAuthState();

  AppUser? currentUser();
}

/// Maps Supabase auth errors to typed app exceptions with error codes.
app_exceptions.AppException mapSupabaseAuthException(
  AuthException exception, {
  bool isPasswordSignIn = false,
}) {
  final code = exception.code?.trim().toLowerCase() ?? '';
  final status = exception.statusCode?.trim();
  final message = exception.message.toLowerCase();

  final isNetwork =
      exception is AuthRetryableFetchException ||
      (status == null &&
          (message.contains('socket') ||
              message.contains('network') ||
              message.contains('connection') ||
              message.contains('failed host') ||
              message.contains('timeout')));
  if (isNetwork) {
    return app_exceptions.NetworkException(exception.message);
  }

  if (status == '429' ||
      code == 'over_request_rate_limit' ||
      code == 'over_email_send_rate_limit' ||
      code == 'over_sms_send_rate_limit' ||
      code == 'rate_limited') {
    return app_exceptions.AuthException(
      exception.message,
      BackendErrorCode.tooManyRequests,
    );
  }

  if (code == 'otp_expired') {
    if (message.contains('invalid otp') ||
        message.contains('invalid token') ||
        message.contains('incorrect')) {
      return app_exceptions.AuthException(
        exception.message,
        BackendErrorCode.otpInvalid,
      );
    }
    return app_exceptions.AuthException(
      exception.message,
      BackendErrorCode.otpExpired,
    );
  }

  if (code == 'invalid_otp' ||
      (!isPasswordSignIn && code == 'invalid_credentials') ||
      code == 'otp_disabled' ||
      message.contains('invalid otp') ||
      message.contains('incorrect')) {
    return app_exceptions.AuthException(
      exception.message,
      BackendErrorCode.otpInvalid,
    );
  }

  if (code == 'invalid_credentials' && isPasswordSignIn) {
    return app_exceptions.AuthException(
      exception.message,
      BackendErrorCode.invalidCredentials,
    );
  }
  if (code == 'weak_password' || code == 'password_too_short') {
    return app_exceptions.AuthException(
      exception.message,
      BackendErrorCode.passwordTooShort,
    );
  }

  if (code == 'email_address_invalid' ||
      (message.contains('email') && message.contains('invalid'))) {
    return app_exceptions.AuthException(
      exception.message,
      BackendErrorCode.invalidEmail,
    );
  }

  if (code.contains('otp') || code.contains('token')) {
    return app_exceptions.AuthException(
      exception.message,
      BackendErrorCode.otpInvalid,
    );
  }

  return app_exceptions.AuthException(
    exception.message,
    code.isEmpty ? null : code,
  );
}

/// Supabase-backed implementation of [AuthRemoteDataSource].
@LazySingleton(as: AuthRemoteDataSource)
class SupabaseAuthRemoteDataSource implements AuthRemoteDataSource {
  const SupabaseAuthRemoteDataSource(this._client);

  final SupabaseClient _client;

  @override
  Future<void> sendEmailOtp(
    String email, {
    required bool shouldCreateUser,
  }) async {
    try {
      await _client.auth.signInWithOtp(
        email: email,
        shouldCreateUser: shouldCreateUser,
      );
    } on AuthException catch (e) {
      throw mapSupabaseAuthException(e);
    } catch (_) {
      throw const app_exceptions.AuthException(
        'Could not send the verification code',
      );
    }
  }

  @override
  Future<AppUser> signInWithPassword({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      final user = _mapUser(response.user ?? _client.auth.currentUser);
      if (user == null) {
        throw const app_exceptions.AuthException(
          'Could not read the signed-in user',
        );
      }
      return user;
    } on AuthException catch (e) {
      throw mapSupabaseAuthException(e, isPasswordSignIn: true);
    } on app_exceptions.AppException {
      rethrow;
    } catch (_) {
      throw const app_exceptions.AuthException('Could not sign in');
    }
  }

  @override
  Future<void> updatePassword(String password) async {
    try {
      await _client.auth.updateUser(UserAttributes(password: password));
    } on AuthException catch (e) {
      throw mapSupabaseAuthException(e);
    } on app_exceptions.AppException {
      rethrow;
    } catch (_) {
      throw const app_exceptions.AuthException('Could not update password');
    }
  }

  @override
  Future<AppUser> verifyEmailOtp({
    required String email,
    required String token,
  }) async {
    try {
      final response = await _client.auth.verifyOTP(
        email: email,
        token: token,
        type: OtpType.email,
      );
      final user = _mapUser(response.user ?? _client.auth.currentUser);
      if (user == null) {
        throw const app_exceptions.AuthException(
          'Could not read the signed-in user',
        );
      }
      return user;
    } on AuthException catch (e) {
      throw mapSupabaseAuthException(e);
    } on app_exceptions.AppException {
      rethrow;
    } catch (_) {
      throw const app_exceptions.AuthException('Could not verify the code');
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } on AuthException catch (e) {
      throw mapSupabaseAuthException(e);
    } catch (_) {
      throw const app_exceptions.AuthException('Could not sign out');
    }
  }

  @override
  Stream<AppUser?> watchAuthState() async* {
    yield currentUser();
    yield* _client.auth.onAuthStateChange.map(
      (state) => _mapUser(state.session?.user),
    );
  }

  @override
  AppUser? currentUser() {
    try {
      return _mapUser(_client.auth.currentUser);
    } catch (_) {
      throw const app_exceptions.AuthException('Could not read the session');
    }
  }

  AppUser? _mapUser(User? user) {
    if (user == null) {
      return null;
    }
    return AppUser(id: user.id, email: user.email);
  }
}
