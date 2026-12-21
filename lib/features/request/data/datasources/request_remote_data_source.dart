import 'dart:async';

import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/exceptions.dart'
    as app_exceptions;
import 'package:blood_donor_finder/features/request/data/models/create_request_rpc_params.dart';
import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class RequestRemoteDataSource {
  Future<String> createBloodRequest(CreateRequestRpcParams params);
}

app_exceptions.AppException mapRequestPostgrestException(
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

@LazySingleton(as: RequestRemoteDataSource)
class SupabaseRequestRemoteDataSource implements RequestRemoteDataSource {
  const SupabaseRequestRemoteDataSource(this._client);

  final SupabaseClient _client;

  @override
  Future<String> createBloodRequest(CreateRequestRpcParams params) async {
    _requireUserId();
    try {
      final raw = await _client.rpc(
        'create_blood_request',
        params: params.toMap(),
      );
      if (raw is! String || raw.trim().isEmpty) {
        throw const FormatException('Missing created request id');
      }
      return raw.trim();
    } on PostgrestException catch (e) {
      throw mapRequestPostgrestException(e);
    } on app_exceptions.AppException {
      rethrow;
    } on TimeoutException catch (e) {
      throw app_exceptions.NetworkException(e.message ?? 'Request timed out');
    } on FormatException catch (e) {
      throw app_exceptions.ServerException(
        code: 'server_error',
        message: e.message,
      );
    } catch (e) {
      throw _mapUnexpected(e);
    }
  }

  void _requireUserId() {
    if (_client.auth.currentUser?.id == null) {
      throw const app_exceptions.AuthException(
        'No active session',
        BackendErrorCode.notAuthenticated,
      );
    }
  }

  app_exceptions.AppException _mapUnexpected(Object error) {
    final lower = error.toString().toLowerCase();
    if (_isNetworkText(lower)) {
      return app_exceptions.NetworkException(error.toString());
    }
    return app_exceptions.ServerException(
      code: 'server_error',
      message: 'Could not create the blood request',
    );
  }
}
