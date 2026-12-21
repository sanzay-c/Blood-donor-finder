import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/exceptions.dart'
    as app_exceptions;
import 'package:blood_donor_finder/features/profile/data/models/donor_profile_model.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/donor_profile.dart';
import 'package:blood_donor_finder/features/profile/domain/entities/donor_profile_input.dart';
import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Remote donor profile operations through Supabase RPCs.
abstract interface class DonorProfileRemoteDataSource {
  Future<DonorProfile?> getMyDonorProfile();

  Future<DonorProfile> saveDonorProfile(DonorProfileInput input);
}

/// Maps RPC/Postgrest failures to typed exceptions with backend error codes.
app_exceptions.AppException mapDonorPostgrestException(
  PostgrestException exception,
) {
  final code = (exception.code ?? '').trim();
  final message = exception.message;
  final lower = '$message ${exception.details ?? ''} ${exception.hint ?? ''}'
      .toLowerCase();

  final isNetwork =
      lower.contains('socket') ||
      lower.contains('network') ||
      lower.contains('connection') ||
      lower.contains('failed host') ||
      lower.contains('timeout') ||
      lower.contains('clientexception');
  if (isNetwork) {
    return app_exceptions.NetworkException(message);
  }

  if (code == '42501') {
    return app_exceptions.ServerException(
      code: BackendErrorCode.notAllowed,
      message: message,
    );
  }

  final normalized = message.trim().toLowerCase();
  for (final known in BackendErrorCode.all) {
    if (normalized == known ||
        normalized.startsWith('$known ') ||
        normalized.startsWith('$known:')) {
      return app_exceptions.ServerException(code: known, message: message);
    }
  }

  if (code == 'PGRST301' ||
      code == 'PGRST302' ||
      lower.contains('jwt expired') ||
      lower.contains('not authenticated')) {
    return app_exceptions.ServerException(
      code: BackendErrorCode.notAuthenticated,
      message: message,
    );
  }

  return app_exceptions.ServerException(
    code: code.isEmpty ? 'server_error' : code,
    message: message,
  );
}

/// Supabase-backed implementation of [DonorProfileRemoteDataSource].
@LazySingleton(as: DonorProfileRemoteDataSource)
class SupabaseDonorProfileRemoteDataSource
    implements DonorProfileRemoteDataSource {
  const SupabaseDonorProfileRemoteDataSource(this._client);

  final SupabaseClient _client;

  @override
  Future<DonorProfile?> getMyDonorProfile() async {
    _requireUserId();
    try {
      final raw = await _client.rpc('get_my_donor_profile');
      final model = DonorProfileModel.fromRpcResult(raw);
      return model?.toEntity();
    } on PostgrestException catch (e) {
      throw mapDonorPostgrestException(e);
    } on app_exceptions.AppException {
      rethrow;
    } on FormatException catch (e) {
      throw app_exceptions.ServerException(
        code: 'server_error',
        message: e.message,
      );
    } catch (_) {
      throw const app_exceptions.ServerException(
        code: 'server_error',
        message: 'Could not load the donor profile',
      );
    }
  }

  @override
  Future<DonorProfile> saveDonorProfile(DonorProfileInput input) async {
    _requireUserId();
    try {
      await _client.rpc(
        'save_donor_profile',
        params: {
          'p_blood_group': input.bloodGroup.value,
          'p_date_of_birth': _formatDate(input.dateOfBirth),
          'p_district': input.district,
          'p_lat': input.latitude,
          'p_lng': input.longitude,
          'p_last_donation_date': input.lastDonationDate == null
              ? null
              : _formatDate(input.lastDonationDate!),
          'p_is_available': input.isAvailable,
          'p_consent': input.consent,
        },
      );
      final saved = await getMyDonorProfile();
      if (saved == null) {
        throw const app_exceptions.ServerException(
          code: 'server_error',
          message: 'Could not read the saved donor profile',
        );
      }
      return saved;
    } on PostgrestException catch (e) {
      throw mapDonorPostgrestException(e);
    } on app_exceptions.AppException {
      rethrow;
    } catch (_) {
      throw const app_exceptions.ServerException(
        code: 'server_error',
        message: 'Could not save the donor profile',
      );
    }
  }

  void _requireUserId() {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw const app_exceptions.AuthException(
        'No active session',
        BackendErrorCode.notAuthenticated,
      );
    }
  }

  static String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year.toString().padLeft(4, '0')}-$month-$day';
  }
}
