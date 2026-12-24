import 'dart:async';

import 'package:blood_donor_finder/core/error/error_code_mapper.dart';
import 'package:blood_donor_finder/core/error/exceptions.dart'
    as app_exceptions;
import 'package:blood_donor_finder/core/error/postgrest_exception_mapper.dart';
import 'package:blood_donor_finder/features/admin/data/models/admin_audit_entry_model.dart';
import 'package:blood_donor_finder/features/admin/data/models/admin_dashboard_stats_model.dart';
import 'package:blood_donor_finder/features/admin/data/models/admin_donor_model.dart';
import 'package:blood_donor_finder/features/admin/data/models/admin_json.dart';
import 'package:blood_donor_finder/features/admin/data/models/admin_report_model.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_audit_entry.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_dashboard_stats.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_donor.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_page.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_report.dart';
import 'package:blood_donor_finder/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class AdminRemoteDataSource {
  Future<AdminDashboardStats> getDashboardStats();

  Future<AdminPage<AdminDonorSummary>> listDonors({
    required AdminDonorFilter filter,
    required String search,
    required int limit,
    required int offset,
  });

  Future<AdminUserDetail> getUser(String userId);

  Future<void> setDonorVerified({
    required String userId,
    required bool verified,
  });

  Future<void> setUserSuspended({
    required String userId,
    required bool suspended,
    required String reason,
  });

  Future<AdminPage<AdminReport>> listReports({
    AdminReportStatus? status,
    required int limit,
    required int offset,
  });

  Future<AdminReport> getReport(String reportId);

  Future<void> updateReport({
    required String reportId,
    required AdminReportStatus status,
    String? note,
  });

  Future<AdminPage<AdminAuditEntry>> listAudit({
    required int limit,
    required int offset,
  });
}

class SupabaseAdminRemoteDataSource implements AdminRemoteDataSource {
  const SupabaseAdminRemoteDataSource(this._client);

  final SupabaseClient _client;

  @override
  Future<AdminDashboardStats> getDashboardStats() {
    return _guard(() async {
      final raw = await _client.rpc('admin_dashboard_stats');
      return AdminDashboardStatsModel.fromJson(raw).toEntity();
    });
  }

  @override
  Future<AdminPage<AdminDonorSummary>> listDonors({
    required AdminDonorFilter filter,
    required String search,
    required int limit,
    required int offset,
  }) {
    return _guard(() async {
      final raw = await _client.rpc(
        'admin_list_donors',
        params: {
          'p_filter': filter.rpcValue,
          'p_search': search.trim(),
          'p_limit': limit,
          'p_offset': offset,
        },
      );
      final parsed = parsePageRows(raw);
      final items = parsed.rows
          .map(AdminDonorModel.fromJson)
          .map((model) => model.toEntity())
          .toList(growable: false);
      return AdminPage(
        items: items,
        limit: limit,
        offset: offset,
        total: parsed.total,
      );
    });
  }

  @override
  Future<AdminUserDetail> getUser(String userId) {
    return _guard(() async {
      final raw = await _client.rpc(
        'admin_get_user',
        params: {'p_user': userId},
      );
      final object = unwrapDetailObject(
        raw,
        preferredKeys: const ['user', 'profile'],
      );
      return AdminUserDetailModel.fromJson(object).toEntity();
    });
  }

  @override
  Future<void> setDonorVerified({
    required String userId,
    required bool verified,
  }) {
    return _guard(() async {
      await _client.rpc(
        'admin_verify_donor',
        params: {'p_user': userId, 'p_verified': verified},
      );
    });
  }

  @override
  Future<void> setUserSuspended({
    required String userId,
    required bool suspended,
    required String reason,
  }) {
    return _guard(() async {
      await _client.rpc(
        'admin_set_suspended',
        params: {
          'p_user': userId,
          'p_suspended': suspended,
          'p_reason': reason.trim(),
        },
      );
    });
  }

  @override
  Future<AdminPage<AdminReport>> listReports({
    AdminReportStatus? status,
    required int limit,
    required int offset,
  }) {
    return _guard(() async {
      final raw = await _client.rpc(
        'admin_list_reports',
        params: {
          'p_status': status?.name,
          'p_limit': limit,
          'p_offset': offset,
        },
      );
      final parsed = parsePageRows(raw);
      final items = parsed.rows
          .map(AdminReportModel.fromJson)
          .map((model) => model.toEntity())
          .toList(growable: false);
      return AdminPage(
        items: items,
        limit: limit,
        offset: offset,
        total: parsed.total,
      );
    });
  }

  @override
  Future<AdminReport> getReport(String reportId) {
    return _guard(() async {
      final raw = await _client.rpc(
        'admin_get_report',
        params: {'p_report': reportId},
      );
      final object = unwrapDetailObject(raw, preferredKeys: const ['report']);
      return AdminReportModel.fromJson(object).toEntity();
    });
  }

  @override
  Future<void> updateReport({
    required String reportId,
    required AdminReportStatus status,
    String? note,
  }) {
    return _guard(() async {
      final trimmed = note?.trim();
      await _client.rpc(
        'admin_update_report',
        params: {
          'p_report': reportId,
          'p_status': status.name,
          'p_note': trimmed == null || trimmed.isEmpty ? null : trimmed,
        },
      );
    });
  }

  @override
  Future<AdminPage<AdminAuditEntry>> listAudit({
    required int limit,
    required int offset,
  }) {
    return _guard(() async {
      final raw = await _client.rpc(
        'admin_list_audit',
        params: {'p_limit': limit, 'p_offset': offset},
      );
      final parsed = parsePageRows(raw);
      final items = parsed.rows
          .map(AdminAuditEntryModel.fromJson)
          .map((model) => model.toEntity())
          .toList(growable: false);
      return AdminPage(
        items: items,
        limit: limit,
        offset: offset,
        total: parsed.total,
      );
    });
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    _requireUserId();
    try {
      return await action();
    } on PostgrestException catch (e) {
      throw mapPostgrestException(e);
    } on AuthException catch (e) {
      throw mapSupabaseAuthException(e);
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
    return app_exceptions.ServerException(
      code: 'server_error',
      message: error.toString(),
    );
  }
}
