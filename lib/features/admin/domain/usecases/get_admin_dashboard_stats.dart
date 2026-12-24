import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_dashboard_stats.dart';
import 'package:blood_donor_finder/features/admin/domain/repositories/admin_repository.dart';
import 'package:fpdart/fpdart.dart';

class GetAdminDashboardStats implements UseCase<AdminDashboardStats, NoParams> {
  const GetAdminDashboardStats(this._repository);

  final AdminRepository _repository;

  @override
  Future<Either<Failure, AdminDashboardStats>> call(NoParams params) {
    return _repository.getDashboardStats();
  }
}
