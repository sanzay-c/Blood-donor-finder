import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/exceptions.dart'
    as app_exceptions;
import 'package:blood_donor_finder/features/home/data/models/my_open_request_model.dart';
import 'package:blood_donor_finder/features/home/data/models/nearby_request_model.dart';
import 'package:blood_donor_finder/features/home/domain/constants/home_constants.dart';
import 'package:blood_donor_finder/features/home/domain/entities/my_open_request.dart';
import 'package:blood_donor_finder/features/home/domain/entities/nearby_request.dart';
import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Remote home operations. All Supabase calls for F04 live here.
abstract interface class HomeRemoteDataSource {
  Future<List<NearbyRequest>> getNearbyRequests({
    required double latitude,
    required double longitude,
    required int radiusKm,
  });

  Future<List<MyOpenRequest>> getMyOpenRequests();

  Future<int> getDonationGapDays();

  Future<String> getMyDisplayName();
}

/// Maps home RPC/Postgrest errors to coded exceptions.
app_exceptions.AppException mapHomePostgrestException(
  PostgrestException exception,
) {
  final code = (exception.code ?? '').trim();
  final message = exception.message;
  final lower = '$message ${exception.details ?? ''} ${exception.hint ?? ''}'
      .toLowerCase();

  if (_isNetworkText(lower)) {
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

bool _isNetworkText(String lower) {
  return lower.contains('socket') ||
      lower.contains('network') ||
      lower.contains('connection') ||
      lower.contains('failed host') ||
      lower.contains('timeout') ||
      lower.contains('clientexception');
}

/// Supabase implementation of [HomeRemoteDataSource].
@LazySingleton(as: HomeRemoteDataSource)
class SupabaseHomeRemoteDataSource implements HomeRemoteDataSource {
  const SupabaseHomeRemoteDataSource(this._client);

  final SupabaseClient _client;

  @override
  Future<List<NearbyRequest>> getNearbyRequests({
    required double latitude,
    required double longitude,
    required int radiusKm,
  }) async {
    _requireUserId();
    try {
      final raw = await _client.rpc(
        'nearby_requests',
        params: {
          'p_lat': latitude,
          'p_lng': longitude,
          'p_radius_km': radiusKm,
        },
      );
      if (raw == null) {
        return const [];
      }
      if (raw is! List) {
        throw const FormatException('Unexpected nearby requests response');
      }
      return raw
          .map(
            (row) => NearbyRequestModel.fromJson(
              Map<String, dynamic>.from(row as Map),
            ).toEntity(),
          )
          .toList(growable: false);
    } on PostgrestException catch (e) {
      throw mapHomePostgrestException(e);
    } on app_exceptions.AppException {
      rethrow;
    } on FormatException catch (e) {
      throw app_exceptions.ServerException(
        code: 'server_error',
        message: e.message,
      );
    } catch (e) {
      throw _mapUnexpected(e, 'Could not load nearby requests');
    }
  }

  @override
  Future<List<MyOpenRequest>> getMyOpenRequests() async {
    final userId = _requireUserId();
    try {
      final rows = await _client
          .from('blood_requests')
          .select(
            'id, patient_blood_group, units, hospital_name, status, needed_by',
          )
          .eq('requester_id', userId)
          .eq('status', 'open')
          .order('created_at', ascending: false)
          .limit(3);
      return rows
          .map(
            (row) => MyOpenRequestModel.fromJson(
              Map<String, dynamic>.from(row),
            ).toEntity(),
          )
          .toList(growable: false);
    } on PostgrestException catch (e) {
      throw mapHomePostgrestException(e);
    } on app_exceptions.AppException {
      rethrow;
    } on FormatException catch (e) {
      throw app_exceptions.ServerException(
        code: 'server_error',
        message: e.message,
      );
    } catch (e) {
      throw _mapUnexpected(e, 'Could not load your requests');
    }
  }

  @override
  Future<int> getDonationGapDays() async {
    _requireUserId();
    try {
      final row = await _client
          .from('app_config')
          .select('value')
          .eq('key', donationGapConfigKey)
          .maybeSingle();
      final raw = row?['value'];
      final parsed = raw is String ? int.tryParse(raw.trim()) : null;
      if (parsed == null || parsed <= 0) {
        return donationGapFallbackDays;
      }
      return parsed;
    } on PostgrestException catch (e) {
      throw mapHomePostgrestException(e);
    } on app_exceptions.AppException {
      rethrow;
    } catch (e) {
      throw _mapUnexpected(e, 'Could not load donation settings');
    }
  }

  @override
  Future<String> getMyDisplayName() async {
    final userId = _requireUserId();
    try {
      final row = await _client
          .from('profiles')
          .select('full_name')
          .eq('id', userId)
          .maybeSingle();
      return (row?['full_name'] as String?)?.trim() ?? '';
    } on PostgrestException catch (e) {
      throw mapHomePostgrestException(e);
    } on app_exceptions.AppException {
      rethrow;
    } catch (e) {
      throw _mapUnexpected(e, 'Could not load your profile');
    }
  }

  String _requireUserId() {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw const app_exceptions.AuthException(
        'No active session',
        BackendErrorCode.notAuthenticated,
      );
    }
    return userId;
  }

  app_exceptions.AppException _mapUnexpected(Object error, String fallback) {
    final lower = error.toString().toLowerCase();
    if (_isNetworkText(lower)) {
      return app_exceptions.NetworkException(error.toString());
    }
    return app_exceptions.ServerException(
      code: 'server_error',
      message: fallback,
    );
  }
}
