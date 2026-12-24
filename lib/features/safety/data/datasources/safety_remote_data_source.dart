import 'dart:async';

import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/exceptions.dart'
    as app_exceptions;
import 'package:blood_donor_finder/core/error/postgrest_exception_mapper.dart';
import 'package:blood_donor_finder/features/safety/data/models/blocked_user_model.dart';
import 'package:blood_donor_finder/features/safety/domain/entities/blocked_user.dart';
import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class SafetyRemoteDataSource {
  Future<void> reportMatch({
    required String matchId,
    required String reason,
    String? details,
    required bool block,
  });

  Future<void> blockUserForMatch(String matchId);

  Future<List<BlockedUser>> listMyBlocks();

  Future<void> unblockUser(String blockedId);
}

@LazySingleton(as: SafetyRemoteDataSource)
class SupabaseSafetyRemoteDataSource implements SafetyRemoteDataSource {
  const SupabaseSafetyRemoteDataSource(this._client);

  final SupabaseClient _client;

  @override
  Future<void> reportMatch({
    required String matchId,
    required String reason,
    String? details,
    required bool block,
  }) {
    return _guard(() async {
      await _client.rpc(
        'report_match',
        params: {
          'p_match_id': matchId,
          'p_reason': reason,
          'p_details': details,
          'p_block': block,
        },
      );
    });
  }

  @override
  Future<void> blockUserForMatch(String matchId) {
    return _guard(() async {
      await _client.rpc(
        'block_user_for_match',
        params: {'p_match_id': matchId},
      );
    });
  }

  @override
  Future<List<BlockedUser>> listMyBlocks() async {
    final rows = await _guard(() async {
      final raw = await _client.rpc('list_my_blocks');
      return _rows(raw)
          .map(BlockedUserModel.fromRow)
          .map((model) => model.toEntity())
          .toList(growable: false);
    });
    return List.unmodifiable(rows);
  }

  @override
  Future<void> unblockUser(String blockedId) {
    return _guard(() async {
      await _client.rpc('unblock_user', params: {'p_blocked_id': blockedId});
    });
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    _requireUserId();
    try {
      return await action();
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

  void _requireUserId() {
    final userId = _client.auth.currentUser?.id;
    if (userId == null || userId.isEmpty) {
      throw const app_exceptions.AuthException(
        'No active session',
        BackendErrorCode.notAuthenticated,
      );
    }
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
      message: 'Safety request failed',
    );
  }
}
