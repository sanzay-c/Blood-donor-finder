import 'dart:async';

import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/exceptions.dart'
    as app_exceptions;
import 'package:blood_donor_finder/core/error/postgrest_exception_mapper.dart';
import 'package:blood_donor_finder/features/history/data/models/donation_record_model.dart';
import 'package:blood_donor_finder/features/history/data/models/donation_summary_model.dart';
import 'package:blood_donor_finder/features/history/domain/entities/donation_page_result.dart';
import 'package:blood_donor_finder/features/history/domain/entities/donation_record.dart';
import 'package:blood_donor_finder/features/history/domain/entities/donation_summary.dart';
import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class HistoryRemoteDataSource {
  Future<DonationSummary> getDonationSummary();

  Future<DonationPageResult> listMyDonations({
    required int limit,
    required int offset,
  });

  Future<void> markDonated(String matchId);
}

@LazySingleton(as: HistoryRemoteDataSource)
class SupabaseHistoryRemoteDataSource implements HistoryRemoteDataSource {
  const SupabaseHistoryRemoteDataSource(this._client);

  final SupabaseClient _client;

  @override
  Future<DonationSummary> getDonationSummary() async {
    _requireUserId();
    try {
      final raw = await _client.rpc('get_donation_summary');
      return DonationSummaryModel.fromRpcResult(raw);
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
  Future<DonationPageResult> listMyDonations({
    required int limit,
    required int offset,
  }) async {
    _requireUserId();
    try {
      final raw = await _client.rpc(
        'list_my_donations',
        params: {'p_limit': limit, 'p_offset': offset},
      );
      final rows = _rows(raw);
      final items = List<DonationRecord>.unmodifiable(
        rows.map(DonationRecordModel.fromRow),
      );
      return DonationPageResult(items: items, hasMore: rows.length == limit);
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
  Future<void> markDonated(String matchId) async {
    _requireUserId();
    try {
      await _client.rpc('mark_donated', params: {'p_match_id': matchId});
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
      message: 'Could not load donation history',
    );
  }
}
