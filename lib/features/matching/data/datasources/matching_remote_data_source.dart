import 'dart:async';

import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/exceptions.dart'
    as app_exceptions;
import 'package:blood_donor_finder/features/matching/data/models/search_progress_model.dart';
import 'package:blood_donor_finder/features/matching/domain/constants/matching_constants.dart';
import 'package:blood_donor_finder/features/matching/domain/entities/search_progress.dart';
import 'package:injectable/injectable.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class MatchingRemoteDataSource {
  Stream<SearchProgress> watchSearchProgress(String requestId);

  Future<void> closeRequest(String requestId, {required String status});
}

app_exceptions.AppException mapMatchingPostgrestException(
  PostgrestException exception,
) {
  final code = (exception.code ?? '').trim();
  final message = exception.message;
  final lower = '$message ${exception.details ?? ''} ${exception.hint ?? ''}'
      .toLowerCase();

  if (code == '42501') {
    return app_exceptions.ServerException(
      code: BackendErrorCode.notAllowed,
      message: message,
    );
  }
  if (code == 'PGRST116') {
    return app_exceptions.ServerException(
      code: BackendErrorCode.requestNotFound,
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
  if (_isNetworkText(lower)) {
    return app_exceptions.NetworkException(message);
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

@LazySingleton(as: MatchingRemoteDataSource)
class SupabaseMatchingRemoteDataSource implements MatchingRemoteDataSource {
  const SupabaseMatchingRemoteDataSource(this._client);

  final SupabaseClient _client;

  @override
  Stream<SearchProgress> watchSearchProgress(String requestId) {
    late final StreamController<SearchProgress> controller;
    Timer? pollTimer;
    Timer? debounceTimer;
    RealtimeChannel? channel;
    var disposed = false;
    var refreshing = false;
    var refreshAgain = false;

    Future<void> refresh() async {
      if (disposed) {
        return;
      }
      if (refreshing) {
        refreshAgain = true;
        return;
      }
      refreshing = true;
      try {
        final progress = await _fetchProgress(requestId);
        if (!disposed) {
          controller.add(progress);
        }
      } catch (error, stackTrace) {
        if (!disposed) {
          controller.addError(error, stackTrace);
        }
      } finally {
        refreshing = false;
        if (refreshAgain && !disposed) {
          refreshAgain = false;
          unawaited(refresh());
        }
      }
    }

    void scheduleRefetch() {
      if (disposed) {
        return;
      }
      debounceTimer?.cancel();
      debounceTimer = Timer(
        MatchingConstants.realtimeDebounce,
        () => unawaited(refresh()),
      );
    }

    void setupRealtime() {
      try {
        final realtimeChannel = _client
            .channel('request-search-$requestId')
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'request_matches',
              filter: PostgresChangeFilter(
                type: PostgresChangeFilterType.eq,
                column: 'request_id',
                value: requestId,
              ),
              callback: (_) => scheduleRefetch(),
            )
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'blood_requests',
              filter: PostgresChangeFilter(
                type: PostgresChangeFilterType.eq,
                column: 'id',
                value: requestId,
              ),
              callback: (_) => scheduleRefetch(),
            );

        realtimeChannel.subscribe((status, _) {
          if (disposed) {
            return;
          }
          if (status == RealtimeSubscribeStatus.channelError ||
              status == RealtimeSubscribeStatus.timedOut) {
            if (identical(channel, realtimeChannel)) {
              channel = null;
            }
            unawaited(_removeChannel(realtimeChannel));
          }
        });
        channel = realtimeChannel;
      } catch (_) {
        channel = null;
      }
    }

    controller = StreamController<SearchProgress>(
      onListen: () {
        unawaited(refresh());
        pollTimer = Timer.periodic(
          MatchingConstants.pollInterval,
          (_) => unawaited(refresh()),
        );
        setupRealtime();
      },
      onCancel: () async {
        disposed = true;
        pollTimer?.cancel();
        debounceTimer?.cancel();
        final active = channel;
        channel = null;
        if (active != null) {
          await _removeChannel(active);
        }
      },
    );

    return controller.stream;
  }

  @override
  Future<void> closeRequest(String requestId, {required String status}) async {
    _requireUserId();
    try {
      await _client.rpc(
        'close_request',
        params: {'p_request_id': requestId, 'p_status': status},
      );
    } on PostgrestException catch (e) {
      throw mapMatchingPostgrestException(e);
    } on app_exceptions.AppException {
      rethrow;
    } on TimeoutException catch (e) {
      throw app_exceptions.NetworkException(e.message ?? 'Request timed out');
    } catch (e) {
      throw _mapUnexpected(e);
    }
  }

  Future<SearchProgress> _fetchProgress(String requestId) async {
    _requireUserId();
    try {
      final request = await _client
          .from('blood_requests')
          .select(
            'id, status, units, search_radius_km, last_batch_at, expires_at, '
            'patient_blood_group, hospital_name, urgency, needed_by',
          )
          .eq('id', requestId)
          .single();
      final rawMatches = await _client
          .from('request_matches')
          .select('status')
          .eq('request_id', requestId);
      final matches = rawMatches
          .map((row) => Map<String, dynamic>.from(row as Map))
          .toList(growable: false);
      return SearchProgressModel.fromRows(
        request: Map<String, dynamic>.from(request),
        matches: matches,
      );
    } on PostgrestException catch (e) {
      throw mapMatchingPostgrestException(e);
    } on app_exceptions.AppException {
      rethrow;
    } on FormatException catch (e) {
      throw app_exceptions.ServerException(
        code: 'server_error',
        message: e.message,
      );
    } on TimeoutException catch (e) {
      throw app_exceptions.NetworkException(e.message ?? 'Request timed out');
    } catch (e) {
      throw _mapUnexpected(e);
    }
  }

  Future<void> _removeChannel(RealtimeChannel channel) async {
    try {
      await _client.removeChannel(channel);
    } catch (_) {
      // Realtime is optional; polling remains active.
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
    return const app_exceptions.ServerException(
      code: 'server_error',
      message: 'Could not load matching progress',
    );
  }
}
