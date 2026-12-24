import 'package:blood_donor_finder/core/error/failures.dart';
import 'package:blood_donor_finder/core/usecase/usecase.dart';
import 'package:blood_donor_finder/features/admin/domain/entities/admin_report.dart';
import 'package:blood_donor_finder/features/admin/domain/repositories/admin_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

class UpdateAdminReportParams extends Equatable {
  const UpdateAdminReportParams({
    required this.reportId,
    required this.status,
    this.note,
  });

  final String reportId;
  final AdminReportStatus status;
  final String? note;

  @override
  List<Object?> get props => [reportId, status, note];
}

class UpdateAdminReport implements UseCase<Unit, UpdateAdminReportParams> {
  const UpdateAdminReport(this._repository);

  final AdminRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(UpdateAdminReportParams params) {
    return _repository.updateReport(
      reportId: params.reportId,
      status: params.status,
      note: params.note,
    );
  }
}
