import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/exceptions.dart'
    as app_exceptions;
import 'package:blood_donor_finder/features/auth/data/models/profile_model.dart';
import 'package:blood_donor_finder/features/auth/domain/entities/profile.dart';
import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Remote profile operations on `public.profiles`.
abstract interface class ProfileRemoteDataSource {
  Future<Profile> getMyProfile();

  Future<Profile> saveMyProfile({
    required String fullName,
    required String phone,
  });

  Future<Profile> updateMyName({required String fullName});

  Future<Profile> updateMyPhone({required String phone});

  Future<Profile> updatePushPreferences({
    required bool pushRequests,
    required bool pushUpdates,
  });

  Future<Profile> updatePreferredLocale({required String locale});
}

/// Maps Supabase/Postgres errors on profile writes to coded exceptions.
app_exceptions.AppException mapProfilePostgrestException(
  PostgrestException exception,
) {
  final code = exception.code;
  final details = '${exception.message} ${exception.details ?? ''}';
  final lowerDetails = details.toLowerCase();

  if (code == '23505' &&
      (lowerDetails.contains('phone') ||
          lowerDetails.contains('profiles_phone_unique'))) {
    return app_exceptions.ServerException(
      code: BackendErrorCode.phoneTaken,
      message: exception.message,
    );
  }

  if (code == '23514' &&
      (lowerDetails.contains('phone') ||
          lowerDetails.contains('profiles_phone_format'))) {
    return app_exceptions.ServerException(
      code: BackendErrorCode.phoneInvalid,
      message: exception.message,
    );
  }

  if (code == '23514' || code == '23502') {
    if (lowerDetails.contains('full_name') || lowerDetails.contains('name')) {
      return app_exceptions.ServerException(
        code: lowerDetails.contains('required')
            ? BackendErrorCode.nameRequired
            : BackendErrorCode.nameInvalid,
        message: exception.message,
      );
    }
  }

  if (code == '42501') {
    return app_exceptions.ServerException(
      code: BackendErrorCode.notAllowed,
      message: exception.message,
    );
  }

  return app_exceptions.ServerException(
    code: code ?? 'server_error',
    message: exception.message,
  );
}

/// Supabase-backed implementation of [ProfileRemoteDataSource].
@LazySingleton(as: ProfileRemoteDataSource)
class SupabaseProfileRemoteDataSource implements ProfileRemoteDataSource {
  const SupabaseProfileRemoteDataSource(this._client);

  static const String _columns =
      'id, email, full_name, phone, is_suspended, preferred_locale, push_requests, push_updates';

  final SupabaseClient _client;

  @override
  Future<Profile> getMyProfile() async {
    final userId = _requireUserId();
    try {
      final row = await _client
          .from('profiles')
          .select(_columns)
          .eq('id', userId)
          .single();
      return ProfileModel.fromJson(row).toEntity();
    } on PostgrestException catch (e) {
      throw mapProfilePostgrestException(e);
    } on app_exceptions.AppException {
      rethrow;
    } catch (_) {
      throw const app_exceptions.ServerException(
        code: 'server_error',
        message: 'Could not load the profile',
      );
    }
  }

  @override
  Future<Profile> saveMyProfile({
    required String fullName,
    required String phone,
  }) async {
    final userId = _requireUserId();
    try {
      final row = await _client
          .from('profiles')
          .update({'full_name': fullName, 'phone': phone})
          .eq('id', userId)
          .select(_columns)
          .single();
      return ProfileModel.fromJson(row).toEntity();
    } on PostgrestException catch (e) {
      throw mapProfilePostgrestException(e);
    } on app_exceptions.AppException {
      rethrow;
    } catch (_) {
      throw const app_exceptions.ServerException(
        code: 'server_error',
        message: 'Could not save the profile',
      );
    }
  }

  @override
  Future<Profile> updateMyName({required String fullName}) {
    return _update({'full_name': fullName});
  }

  @override
  Future<Profile> updateMyPhone({required String phone}) {
    return _update({'phone': phone});
  }

  @override
  Future<Profile> updatePushPreferences({
    required bool pushRequests,
    required bool pushUpdates,
  }) {
    return _update({
      'push_requests': pushRequests,
      'push_updates': pushUpdates,
    });
  }

  @override
  Future<Profile> updatePreferredLocale({required String locale}) {
    return _update({'preferred_locale': locale});
  }

  Future<Profile> _update(Map<String, dynamic> values) async {
    final userId = _requireUserId();
    try {
      final row = await _client
          .from('profiles')
          .update(values)
          .eq('id', userId)
          .select(_columns)
          .single();
      return ProfileModel.fromJson(row).toEntity();
    } on PostgrestException catch (e) {
      throw mapProfilePostgrestException(e);
    } on app_exceptions.AppException {
      rethrow;
    } catch (_) {
      throw const app_exceptions.ServerException(
        code: 'server_error',
        message: 'Could not update the profile',
      );
    }
  }

  String _requireUserId() {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw const app_exceptions.AuthException('No active session');
    }
    return userId;
  }
}
