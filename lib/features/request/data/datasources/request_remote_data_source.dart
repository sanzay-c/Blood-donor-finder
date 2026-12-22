import 'dart:async';

import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/exceptions.dart'
    as app_exceptions;
import 'package:blood_donor_finder/core/error/postgrest_exception_mapper.dart';
import 'package:blood_donor_finder/features/request/data/models/request_detail_model.dart';
import 'package:blood_donor_finder/features/request/data/models/request_summary_model.dart';
import 'package:blood_donor_finder/features/request/domain/constants/request_constants.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_detail.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_filter.dart';
import 'package:blood_donor_finder/features/request/domain/entities/request_page_result.dart';
import 'package:blood_donor_finder/features/request/data/models/create_request_rpc_params.dart';
import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class RequestRemoteDataSource {
  Future<String> createBloodRequest(CreateRequestRpcParams params);

  Future<RequestPageResult> getMyRequests({
    required RequestFilter filter,
    required int page,
  });

  Future<RequestDetail> getRequestDetail(String requestId);
}

app_exceptions.AppException mapRequestPostgrestException(
  PostgrestException exception,
) => mapPostgrestException(exception);

@LazySingleton(as: RequestRemoteDataSource)
class SupabaseRequestRemoteDataSource implements RequestRemoteDataSource {
  const SupabaseRequestRemoteDataSource(this._client);

  static const String _summaryFields =
      'id, patient_blood_group, units, hospital_name, urgency, needed_by, '
      'status, created_at, closed_at, expires_at';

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

  @override
  Future<RequestPageResult> getMyRequests({
    required RequestFilter filter,
    required int page,
  }) async {
    final userId = _requireUserId();
    final from = page * RequestConstants.myRequestsPageSize;
    final to = from + RequestConstants.myRequestsPageSize;
    try {
      var query = _client
          .from('blood_requests')
          .select(_summaryFields)
          .eq('requester_id', userId);
      query = switch (filter) {
        RequestFilter.all => query,
        RequestFilter.open => query.eq('status', 'open'),
        RequestFilter.completed => query.eq('status', 'fulfilled'),
        RequestFilter.closed => query.inFilter('status', const [
          'cancelled',
          'expired',
        ]),
      };
      final rawRows = await query
          .order('created_at', ascending: false)
          .range(from, to);
      final rows = rawRows
          .map((row) => Map<String, dynamic>.from(row))
          .toList(growable: false);
      final hasMore = rows.length > RequestConstants.myRequestsPageSize;
      final pageRows = rows
          .take(RequestConstants.myRequestsPageSize)
          .toList(growable: false);
      final counts = await _countMatches(pageRows);
      return RequestPageResult(
        items: List.unmodifiable(
          pageRows.map(
            (row) => RequestSummaryModel.fromRow(
              row,
              acceptedCount: counts[row['id']]?.accepted ?? 0,
              donatedCount: counts[row['id']]?.donated ?? 0,
            ),
          ),
        ),
        hasMore: hasMore,
      );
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

  @override
  Future<RequestDetail> getRequestDetail(String requestId) async {
    final userId = _requireUserId();
    try {
      final rawResult = await _client.rpc(
        'get_my_request',
        params: {'p_request_id': requestId},
      );
      final Map<String, dynamic>? rawRequest = switch (rawResult) {
        final List rows when rows.isNotEmpty => Map<String, dynamic>.from(
          rows.first as Map,
        ),
        final Map row => Map<String, dynamic>.from(row),
        _ => null,
      };
      if (rawRequest == null) {
        throw const app_exceptions.ServerException(
          code: BackendErrorCode.requestNotFound,
          message: 'Request not found',
        );
      }
      final rawMatches = await _client
          .from('request_matches')
          .select('id, status, notified_at, responded_at')
          .eq('request_id', requestId)
          .order('responded_at', ascending: true);
      return RequestDetailModel.fromRows(
        request: rawRequest,
        matches: rawMatches
            .map((row) => Map<String, dynamic>.from(row))
            .toList(growable: false),
        fallbackRequesterId: userId,
      );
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

  Future<Map<String, ({int accepted, int donated})>> _countMatches(
    List<Map<String, dynamic>> rows,
  ) async {
    final ids = rows
        .map((row) => row['id'])
        .whereType<String>()
        .where((id) => id.isNotEmpty)
        .toList(growable: false);
    if (ids.isEmpty) {
      return const {};
    }
    final rawMatches = await _client
        .from('request_matches')
        .select('request_id, status')
        .inFilter('request_id', ids);
    final counts = <String, ({int accepted, int donated})>{};
    for (final raw in rawMatches) {
      final row = Map<String, dynamic>.from(raw);
      final requestId = row['request_id'];
      final status = row['status'];
      if (requestId is! String || status is! String) {
        continue;
      }
      final current = counts[requestId] ?? (accepted: 0, donated: 0);
      counts[requestId] = (
        accepted: current.accepted + (status == 'accepted' ? 1 : 0),
        donated: current.donated + (status == 'donated' ? 1 : 0),
      );
    }
    return counts;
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
      message: 'Could not load blood requests',
    );
  }
}
