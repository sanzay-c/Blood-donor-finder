import 'dart:async';

import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/exceptions.dart'
    as app_exceptions;
import 'package:blood_donor_finder/core/error/postgrest_exception_mapper.dart';
import 'package:blood_donor_finder/features/admin/data/models/admin_status_model.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_access.dart';
import 'package:blood_donor_finder/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class AdminAuthRemoteDataSource {
  Future<AdminSessionCheck> checkSession();

  Future<void> sendEmailOtp(String email);

  Future<void> verifyEmailOtp({required String email, required String token});

  Future<AdminMfaEnrollment> enrollTotp();

  Future<void> verifyTotp({required String factorId, required String code});

  Future<void> signOut();
}

class SupabaseAdminAuthRemoteDataSource implements AdminAuthRemoteDataSource {
  const SupabaseAdminAuthRemoteDataSource(this._client);

  final SupabaseClient _client;

  @override
  Future<AdminSessionCheck> checkSession() async {
    final user = _client.auth.currentUser;
    if (user == null) {
      return const AdminSessionCheck(
        outcome: AdminAccessOutcome.unauthenticated,
      );
    }
    try {
      final raw = await _client.rpc('admin_session_status');
      final payload = AdminStatusPayload.fromJson(raw);
      if (!payload.isAdmin) {
        return const AdminSessionCheck(outcome: AdminAccessOutcome.notAdmin);
      }
      final session = payload.toSession(
        fallbackUserId: user.id,
        fallbackEmail: user.email ?? '',
      );
      return _resolveMfa(session, user);
    } on AuthException catch (e) {
      throw _mapAuthException(e);
    } on PostgrestException catch (e) {
      final mapped = mapPostgrestException(e);
      final code = mapped is app_exceptions.ServerException
          ? mapped.code
          : null;
      if (code == BackendErrorCode.notAllowed) {
        return const AdminSessionCheck(outcome: AdminAccessOutcome.notAdmin);
      }
      if (code == BackendErrorCode.notAuthenticated) {
        return const AdminSessionCheck(
          outcome: AdminAccessOutcome.unauthenticated,
        );
      }
      if (code == BackendErrorCode.mfaRequired) {
        final session = AdminSession(
          userId: user.id,
          email: user.email ?? '',
          fullName: '',
          role: 'admin',
        );
        return _resolveMfa(session, user);
      }
      throw mapped;
    } on FormatException {
      throw const app_exceptions.ServerException(
        code: 'server_error',
        message: 'Could not read admin status',
      );
    } on app_exceptions.AppException {
      rethrow;
    } catch (e) {
      throw _mapUnexpected(e);
    }
  }

  AdminSessionCheck _resolveMfa(AdminSession session, User user) {
    final factors = user.factors ?? const <Factor>[];
    Factor? verifiedTotp;
    for (final factor in factors) {
      if (factor.factorType == FactorType.totp &&
          factor.status == FactorStatus.verified) {
        verifiedTotp = factor;
        break;
      }
    }
    if (verifiedTotp == null) {
      return AdminSessionCheck(
        outcome: AdminAccessOutcome.mfaEnrollmentRequired,
        session: session,
      );
    }
    final aal = _client.auth.mfa.getAuthenticatorAssuranceLevel();
    if (aal.currentLevel != AuthenticatorAssuranceLevels.aal2) {
      return AdminSessionCheck(
        outcome: AdminAccessOutcome.mfaVerificationRequired,
        session: session,
        factorId: verifiedTotp.id,
      );
    }
    return AdminSessionCheck(
      outcome: AdminAccessOutcome.authenticated,
      session: session,
    );
  }

  @override
  Future<void> sendEmailOtp(String email) async {
    try {
      await _client.auth.signInWithOtp(email: email, shouldCreateUser: false);
    } on AuthException catch (e) {
      throw _mapAuthException(e);
    } on app_exceptions.AppException {
      rethrow;
    } catch (e) {
      throw _mapUnexpected(e);
    }
  }

  @override
  Future<void> verifyEmailOtp({
    required String email,
    required String token,
  }) async {
    try {
      await _client.auth.verifyOTP(
        email: email,
        token: token,
        type: OtpType.email,
      );
    } on AuthException catch (e) {
      throw _mapAuthException(e);
    } on app_exceptions.AppException {
      rethrow;
    } catch (e) {
      throw _mapUnexpected(e);
    }
  }

  @override
  Future<AdminMfaEnrollment> enrollTotp() async {
    try {
      if (_client.auth.currentUser == null) {
        throw const app_exceptions.AuthException(
          'No active session',
          BackendErrorCode.notAuthenticated,
        );
      }
      final response = await _client.auth.mfa.enroll(
        factorType: FactorType.totp,
        issuer: 'Blood Donor Finder Admin',
        friendlyName: 'Admin authenticator',
      );
      final totp = response.totp;
      if (totp == null || totp.secret.isEmpty || totp.uri.isEmpty) {
        throw const app_exceptions.ServerException(
          code: 'server_error',
          message: 'Could not start MFA enrollment',
        );
      }
      return AdminMfaEnrollment(
        factorId: response.id,
        secret: totp.secret,
        uri: totp.uri,
      );
    } on AuthException catch (e) {
      throw _mapAuthException(e);
    } on app_exceptions.AppException {
      rethrow;
    } catch (e) {
      throw _mapUnexpected(e);
    }
  }

  @override
  Future<void> verifyTotp({
    required String factorId,
    required String code,
  }) async {
    try {
      await _client.auth.mfa.challengeAndVerify(factorId: factorId, code: code);
    } on AuthException catch (e) {
      throw _mapMfaAuthException(e);
    } on app_exceptions.AppException {
      rethrow;
    } catch (e) {
      throw _mapUnexpected(e);
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } on AuthException catch (e) {
      throw _mapAuthException(e);
    } on app_exceptions.AppException {
      rethrow;
    } catch (e) {
      throw _mapUnexpected(e);
    }
  }

  app_exceptions.AppException _mapAuthException(AuthException e) {
    return mapSupabaseAuthException(e);
  }

  app_exceptions.AppException _mapMfaAuthException(AuthException e) {
    final mapped = mapSupabaseAuthException(e);
    if (mapped is app_exceptions.NetworkException ||
        (mapped is app_exceptions.AuthException &&
            mapped.code == BackendErrorCode.tooManyRequests)) {
      return mapped;
    }
    final lower = '${e.code ?? ''} ${e.message}'.toLowerCase();
    if (lower.contains('expired')) {
      return app_exceptions.AuthException(
        e.message,
        BackendErrorCode.otpExpired,
      );
    }
    return app_exceptions.AuthException(e.message, BackendErrorCode.otpInvalid);
  }

  app_exceptions.AppException _mapUnexpected(Object error) {
    final lower = error.toString().toLowerCase();
    if (lower.contains('socket') ||
        lower.contains('network') ||
        lower.contains('connection') ||
        lower.contains('failed host') ||
        lower.contains('timeout') ||
        lower.contains('clientexception')) {
      return app_exceptions.NetworkException(error.toString());
    }
    return app_exceptions.ServerException(
      code: 'server_error',
      message: error.toString(),
    );
  }
}

Future<T> adminTimeoutGuard<T>(Future<T> Function() action) async {
  try {
    return await action();
  } on TimeoutException catch (e) {
    throw app_exceptions.NetworkException(e.message ?? 'Request timed out');
  }
}
