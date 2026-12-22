import 'dart:async';

import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/exceptions.dart'
    as app_exceptions;
import 'package:blood_donor_finder/core/error/postgrest_exception_mapper.dart';
import 'package:blood_donor_finder/features/incoming/data/models/contact_info_model.dart';
import 'package:blood_donor_finder/features/incoming/data/models/incoming_request_model.dart';
import 'package:blood_donor_finder/features/incoming/domain/entities/contact_info.dart';
import 'package:blood_donor_finder/features/incoming/domain/entities/incoming_filter.dart';
import 'package:blood_donor_finder/features/incoming/domain/entities/incoming_page_result.dart';
import 'package:blood_donor_finder/features/incoming/domain/entities/incoming_request.dart';
import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class IncomingRemoteDataSource {
  Future<IncomingPageResult> listIncomingRequests({
    required IncomingFilter filter,
    required int limit,
    required int offset,
  });

  Future<IncomingRequest> getIncomingRequest(String matchId);

  Future<void> respondToRequest({
    required String matchId,
    required bool accept,
  });

  Future<void> withdrawAcceptance(String matchId);

  Future<ContactInfo> getContact(String matchId);
}

@LazySingleton(as: IncomingRemoteDataSource)
class SupabaseIncomingRemoteDataSource implements IncomingRemoteDataSource {
  const SupabaseIncomingRemoteDataSource(this._client);

  final SupabaseClient _client;

  @override
  Future<IncomingPageResult> listIncomingRequests({
    required IncomingFilter filter,
    required int limit,
    required int offset,
  }) async {
    _requireUserId();
    try {
      final raw = await _client.rpc(
        'list_incoming_requests',
        params: {
          'p_filter': filter.value,
          'p_limit': limit,
          'p_offset': offset,
        },
      );
      final rows = _rows(raw);
      return IncomingPageResult(
        items: List.unmodifiable(rows.map(IncomingRequestModel.fromRow)),
        hasMore: rows.length == limit,
      );
    } on PostgrestException catch (e) {
      throw mapPostgrestException(e);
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

  @override
  Future<IncomingRequest> getIncomingRequest(String matchId) async {
    _requireUserId();
    try {
      final raw = await _client.rpc(
        'get_incoming_request',
        params: {'p_match_id': matchId},
      );
      final rows = _rows(raw);
      if (rows.isEmpty) {
        throw const app_exceptions.ServerException(
          code: BackendErrorCode.matchNotFound,
          message: 'Match not found',
        );
      }
      return IncomingRequestModel.fromRow(rows.first);
    } on PostgrestException catch (e) {
      throw mapPostgrestException(e);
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

  @override
  Future<void> respondToRequest({
    required String matchId,
    required bool accept,
  }) async {
    _requireUserId();
    try {
      await _client.rpc(
        'respond_to_request',
        params: {'p_match_id': matchId, 'p_accept': accept},
      );
    } on PostgrestException catch (e) {
      throw mapPostgrestException(e);
    } on app_exceptions.AppException {
      rethrow;
    } on TimeoutException catch (e) {
      throw app_exceptions.NetworkException(e.message ?? 'Request timed out');
    } catch (e) {
      throw _mapUnexpected(e);
    }
  }

  @override
  Future<void> withdrawAcceptance(String matchId) async {
    _requireUserId();
    try {
      await _client.rpc('withdraw_acceptance', params: {'p_match_id': matchId});
    } on PostgrestException catch (e) {
      throw mapPostgrestException(e);
    } on app_exceptions.AppException {
      rethrow;
    } on TimeoutException catch (e) {
      throw app_exceptions.NetworkException(e.message ?? 'Request timed out');
    } catch (e) {
      throw _mapUnexpected(e);
    }
  }

  @override
  Future<ContactInfo> getContact(String matchId) async {
    _requireUserId();
    try {
      final raw = await _client.rpc(
        'get_contact',
        params: {'p_match_id': matchId},
      );
      final rows = _rows(raw);
      if (rows.isEmpty) {
        throw const app_exceptions.ServerException(
          code: BackendErrorCode.notAllowed,
          message: 'Contact not available',
        );
      }
      return ContactInfoModel.fromRow(rows.first);
    } on PostgrestException catch (e) {
      throw mapPostgrestException(e);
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

  List<Map<String, dynamic>> _rows(Object? raw) {
    if (raw is List) {
      return raw
          .map((row) {
            if (row is! Map) {
              throw const FormatException('Invalid RPC row');
            }
            return Map<String, dynamic>.from(row);
          })
          .toList(growable: false);
    }
    if (raw is Map) {
      return [Map<String, dynamic>.from(raw)];
    }
    throw const FormatException('Invalid RPC response');
  }

  String _requireUserId() {
    final userId = _client.auth.currentUser?.id;
    if (userId == null || userId.isEmpty) {
      throw const app_exceptions.AuthException(
        'No active session',
        BackendErrorCode.notAuthenticated,
      );
    }
    return userId;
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
    return const app_exceptions.ServerException(
      code: 'server_error',
      message: 'Could not load incoming requests',
    );
  }
}
