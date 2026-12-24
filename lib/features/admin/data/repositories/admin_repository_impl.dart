import 'package:blood_donor_finder/core/error/exceptions.dart';
import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/admin/data/datasources/admin_remote_data_source.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_audit_entry.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_dashboard_stats.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_donor.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_page.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_report.dart';
import 'package:blood_donor_finder/features/admin/domain/repositories/admin_repository.dart';
import 'package:fpdart/fpdart.dart';

class AdminRepositoryImpl implements AdminRepository {
  const AdminRepositoryImpl(this._remote);

  final AdminRemoteDataSource _remote;

  @override
  Future<Either<Failure, AdminDashboardStats>> getDashboardStats() {
    return _run(_remote.getDashboardStats);
  }

  @override
  Future<Either<Failure, AdminPage<AdminDonorSummary>>> listDonors({
    AdminDonorFilter filter = AdminDonorFilter.all,
    String search = '',
    int limit = 20,
    int offset = 0,
  }) {
    return _run(
      () => _remote.listDonors(
        filter: filter,
        search: search,
        limit: limit,
        offset: offset,
      ),
    );
  }

  @override
  Future<Either<Failure, AdminUserDetail>> getUser(String userId) {
    return _run(() => _remote.getUser(userId));
  }

  @override
  Future<Either<Failure, Unit>> setDonorVerified({
    required String userId,
    required bool verified,
  }) {
    return _runUnit(
      () => _remote.setDonorVerified(userId: userId, verified: verified),
    );
  }

  @override
  Future<Either<Failure, Unit>> setUserSuspended({
    required String userId,
    required bool suspended,
    required String reason,
  }) {
    return _runUnit(
      () => _remote.setUserSuspended(
        userId: userId,
        suspended: suspended,
        reason: reason,
      ),
    );
  }

  @override
  Future<Either<Failure, AdminPage<AdminReport>>> listReports({
    AdminReportStatus? status,
    int limit = 20,
    int offset = 0,
  }) {
    return _run(
      () => _remote.listReports(status: status, limit: limit, offset: offset),
    );
  }

  @override
  Future<Either<Failure, AdminReport>> getReport(String reportId) {
    return _run(() => _remote.getReport(reportId));
  }

  @override
  Future<Either<Failure, Unit>> updateReport({
    required String reportId,
    required AdminReportStatus status,
    String? note,
  }) {
    return _runUnit(
      () =>
          _remote.updateReport(reportId: reportId, status: status, note: note),
    );
  }

  @override
  Future<Either<Failure, AdminPage<AdminAuditEntry>>> listAudit({
    int limit = 20,
    int offset = 0,
  }) {
    return _run(() => _remote.listAudit(limit: limit, offset: offset));
  }

  Future<Either<Failure, T>> _run<T>(Future<T> Function() action) async {
    try {
      return Right(await action());
    } on AppException catch (e) {
      return Left(_mapException(e));
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  Future<Either<Failure, Unit>> _runUnit(Future<void> Function() action) async {
    return _run(() async {
      await action();
      return unit;
    });
  }

  Failure _mapException(AppException exception) {
    return switch (exception) {
      NetworkException() => NetworkFailure(exception.message),
      AuthException() => AuthFailure(exception.message, exception.code),
      ValidationException() => ValidationFailure(exception.message),
      ServerException() => ServerFailure(
        code: exception.code,
        message: exception.message,
      ),
      CacheException() => UnknownFailure(exception.message),
    };
  }
}
