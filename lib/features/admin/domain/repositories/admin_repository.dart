import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_audit_entry.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_dashboard_stats.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_donor.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_page.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_report.dart';
import 'package:fpdart/fpdart.dart';

abstract interface class AdminRepository {
  Future<Either<Failure, AdminDashboardStats>> getDashboardStats();

  Future<Either<Failure, AdminPage<AdminDonorSummary>>> listDonors({
    AdminDonorFilter filter = AdminDonorFilter.all,
    String search = '',
    int limit = 20,
    int offset = 0,
  });

  Future<Either<Failure, AdminUserDetail>> getUser(String userId);

  Future<Either<Failure, Unit>> setDonorVerified({
    required String userId,
    required bool verified,
  });

  Future<Either<Failure, Unit>> setUserSuspended({
    required String userId,
    required bool suspended,
    required String reason,
  });

  Future<Either<Failure, AdminPage<AdminReport>>> listReports({
    AdminReportStatus? status,
    int limit = 20,
    int offset = 0,
  });

  Future<Either<Failure, AdminReport>> getReport(String reportId);

  Future<Either<Failure, Unit>> updateReport({
    required String reportId,
    required AdminReportStatus status,
    String? note,
  });

  Future<Either<Failure, AdminPage<AdminAuditEntry>>> listAudit({
    int limit = 20,
    int offset = 0,
  });
}
