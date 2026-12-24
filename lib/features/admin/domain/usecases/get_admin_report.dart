import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_report.dart';
import 'package:blood_donor_finder/features/admin/domain/repositories/admin_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

class AdminReportIdParams extends Equatable {
  const AdminReportIdParams({required this.reportId});

  final String reportId;

  @override
  List<Object?> get props => [reportId];
}

class GetAdminReport implements UseCase<AdminReport, AdminReportIdParams> {
  const GetAdminReport(this._repository);

  final AdminRepository _repository;

  @override
  Future<Either<Failure, AdminReport>> call(AdminReportIdParams params) {
    return _repository.getReport(params.reportId);
  }
}
